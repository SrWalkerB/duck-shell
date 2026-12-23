pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Duck

// Conversa com o sistema: teclado, luz noturna, tema dos apps, bloquear e desligar.
Singleton {
    id: s
    readonly property string user: Quickshell.env("USER") ?? ""
    function run(...cmd) { Quickshell.execDetached(cmd); }
    // Sem o arquivo do PAM a tela travaria e nenhuma senha serviria.
    // quiet: chamado sozinho pela tela que apagou, sem reclamar se não der.
    function lock(quiet) { run("sh", "-c", "if [ -e /etc/pam.d/kde ] || [ -e /usr/lib/pam.d/kde ]; then busctl --user call org.freedesktop.ScreenSaver /ScreenSaver org.freedesktop.ScreenSaver Lock; elif [ -z \"$1\" ]; then notify-send -a 'Duck Shell' \"$2\" \"$3\"; fi", "sh", quiet === true ? "1" : "", qsTr("Não dá para bloquear ainda"), qsTr("Falta o arquivo que confere a senha. Rode duck-shell/install-system.sh.")); }
    function powerKey() { const k = Store.data.powerKey; if (k === "ask") Ui.show("power", Quickshell.screens[0]); else if (k === "suspend") suspend(); else if (k === "off") off(); }
    function suspend() { run("systemctl", "suspend"); }
    // Antes de encerrar, confere se um app pediu para esperar (arquivo sem salvar) ou se há cópia no meio.
    property string leaving // logout | reboot | poweroff, enquanto a pergunta está na tela (Leave.qml)
    readonly property var unsaved: [...Power.unsaved, ...Files.jobs.map(j => ({ copy: j }))]
    function leave(how) { if (unsaved.length) leaving = how; else go(how); }
    function reboot() { leave("reboot"); }
    function off() { leave("poweroff"); }
    function logout() { leave("logout"); }
    function go(how) { leaving = ""; if (how !== "logout") run("systemctl", how); else run("sh", "-c", "loginctl terminate-session \"${XDG_SESSION_ID:-$(loginctl show-user \"$USER\" -p Display --value)}\""); }

    function applyNight() { run("sh", "-c", `kwriteconfig6 --file kwinrc --group NightColor --key Mode Constant; kwriteconfig6 --file kwinrc --group NightColor --key NightTemperature ${Store.data.nightTemp}; kwriteconfig6 --notify --file kwinrc --group NightColor --key Active ${Store.data.night}`); }
    function applyLook() { run("sh", Quickshell.shellPath("look.sh"), Store.data.dark ? "dark" : "light", Store.data.accent, Store.data.buttons, Store.data.buttonSide, Lang.now); }
    // O KWin multiplica a duração de todos os efeitos dele por este número.
    function applyMotion() { run("kwriteconfig6", "--notify", "--file", "kdeglobals", "--group", "KDE", "--key", "AnimationDurationFactor", String(Store.data.motion)); }
    Connections { target: Store.data; function onAskPasswordChanged() { s.run("sh", Quickshell.shellPath("lock-rule.sh"), String(Store.data.askPassword)); } function onMotionChanged() { s.applyMotion(); } function onNightChanged() { s.applyNight(); } function onNightTempChanged() { nightSoon.restart(); } function onDarkChanged() { lookSoon.restart(); } function onAccentChanged() { lookSoon.restart(); } function onButtonsChanged() { lookSoon.restart(); } function onButtonSideChanged() { lookSoon.restart(); } function onWallpaperChanged() { s.run("sh", Quickshell.shellPath("wall.sh"), Store.data.wallpaper); } }

    Connections { target: Lang; function onNowChanged() { lookSoon.restart(); } }
    Timer { id: lookSoon; interval: 30; onTriggered: s.applyLook() } // "Voltar ao padrão" muda várias de uma vez
    Timer { id: nightSoon; interval: 250; onTriggered: s.applyNight() } // o controle manda muitos valores enquanto é arrastado

    // Teclados: a lista é a que a pessoa escolheu; qual está valendo agora é o KWin que diz.
    readonly property int maxLayouts: 4 // limite do sistema
    property var keyboards: Keyboards.current()
    property var known: [] // o que o KWin está usando
    readonly property var names: { const n = {}; for (const k of Keyboards.all(Lang.now)) n[k.code + "/" + k.variant] = k.name; return n; }
    readonly property var layouts: { const l = keyboards.length ? keyboards : known; return l.map((k, i) => ({ code: k.code, variant: k.variant, name: names[k.code + "/" + k.variant] ?? k.code, tag: k.code.toUpperCase() + (l.filter(o => o.code === k.code).length > 1 ? " " + (l.slice(0, i + 1).filter(o => o.code === k.code).length) : "") })); }
    property int layout: 0
    function setLayouts(list) { keyboards = list.slice(0, maxLayouts).map(k => ({ code: k.code, variant: k.variant })); if (save.running) save.again = true; else save.running = true; }
    // O KWin só relê o arquivo quando um valor gravado com --notify muda; por isso a lista é apagada antes.
    Process {
        id: save
        property bool again: false
        command: ["sh", "-c", `w() { kwriteconfig6 --file kxkbrc --group Layout --key "$@"; }; w DisplayNames --delete; w Use true; w VariantList "$2"; w LayoutList ""; kwriteconfig6 --notify --file kxkbrc --group Layout --key LayoutList "$1"; sleep .2`, "sh", s.keyboards.map(k => k.code).join(","), s.keyboards.map(k => k.variant).join(",")]
        onExited: { if (again) { again = false; running = true; } else ask.running = true; }
    }
    function setLayout(i) { run("busctl", "--user", "call", "org.kde.keyboard", "/Layouts", "org.kde.KeyboardLayouts", "setLayout", "u", String(i)); }
    function nextLayout() { run("busctl", "--user", "call", "org.kde.keyboard", "/Layouts", "org.kde.KeyboardLayouts", "switchToNextLayout"); }
    Process {
        id: ask
        running: true
        command: ["sh", "-c", "c='busctl --user --json=short call org.kde.keyboard /Layouts org.kde.KeyboardLayouts'; $c getLayoutsList; $c getLayout"]
        stdout: StdioCollector { onStreamFinished: { const l = text.trim().split("\n"); try { s.known = JSON.parse(l[0]).data[0].map(x => ({ code: x[0], variant: "" })); s.layout = JSON.parse(l[1]).data[0]; } catch (e) {} } }
    }
    // Com um teclado só não há o que ouvir.
    Process {
        running: s.layouts.length > 1
        command: ["busctl", "--user", "monitor", "--json=short", "--match", "type='signal',interface='org.kde.KeyboardLayouts'"]
        stdout: SplitParser { onRead: ask.running = true }
    }
}
