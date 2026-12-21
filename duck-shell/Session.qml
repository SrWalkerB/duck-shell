pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Conversa com o sistema: teclado, luz noturna, tema dos apps, bloquear e desligar.
Singleton {
    id: s
    readonly property string user: Quickshell.env("USER") ?? ""
    function run(...cmd) { Quickshell.execDetached(cmd); }
    // Sem o arquivo do PAM a tela travaria e nenhuma senha serviria.
    function lock() { run("sh", "-c", "if [ -e /etc/pam.d/kde ] || [ -e /usr/lib/pam.d/kde ]; then busctl --user call org.freedesktop.ScreenSaver /ScreenSaver org.freedesktop.ScreenSaver Lock; else notify-send -a 'Duck Shell' 'Não dá para bloquear ainda' 'Falta o arquivo que confere a senha. Rode duck-shell/install-system.sh.'; fi"); }
    function suspend() { run("systemctl", "suspend"); }
    function reboot() { run("systemctl", "reboot"); }
    function off() { run("systemctl", "poweroff"); }
    function logout() { run("sh", "-c", "loginctl terminate-session \"${XDG_SESSION_ID:-$(loginctl show-user \"$USER\" -p Display --value)}\""); }

    function applyNight() { run("sh", "-c", `kwriteconfig6 --file kwinrc --group NightColor --key Mode Constant; kwriteconfig6 --file kwinrc --group NightColor --key NightTemperature ${Store.data.nightTemp}; kwriteconfig6 --notify --file kwinrc --group NightColor --key Active ${Store.data.night}`); }
    function applyDark() { run("sh", Quickshell.shellPath("look.sh"), Store.data.dark ? "dark" : "light", Store.data.accent); }
    Connections { target: Store.data; function onNightChanged() { s.applyNight(); } function onNightTempChanged() { nightSoon.restart(); } function onDarkChanged() { s.applyDark(); } function onAccentChanged() { s.applyDark(); } function onWallpaperChanged() { s.run("sh", Quickshell.shellPath("wall.sh"), Store.data.wallpaper); } }

    Timer { id: nightSoon; interval: 250; onTriggered: s.applyNight() } // o controle manda muitos valores enquanto é arrastado

    property var layouts: []
    property int layout: 0
    function setLayout(i) { run("busctl", "--user", "call", "org.kde.keyboard", "/Layouts", "org.kde.KeyboardLayouts", "setLayout", "u", String(i)); }
    function nextLayout() { run("busctl", "--user", "call", "org.kde.keyboard", "/Layouts", "org.kde.KeyboardLayouts", "switchToNextLayout"); }
    Process {
        id: ask
        running: true
        command: ["sh", "-c", "c='busctl --user --json=short call org.kde.keyboard /Layouts org.kde.KeyboardLayouts'; $c getLayoutsList; $c getLayout"]
        stdout: StdioCollector { onStreamFinished: { const l = text.trim().split("\n"); try { s.layouts = JSON.parse(l[0]).data[0].map(x => ({ code: x[0], name: x[2] })); s.layout = JSON.parse(l[1]).data[0]; } catch (e) {} } }
    }
    // Com um teclado só não há o que ouvir.
    Process {
        running: s.layouts.length > 1
        command: ["busctl", "--user", "monitor", "--json=short", "--match", "type='signal',interface='org.kde.KeyboardLayouts'"]
        stdout: SplitParser { onRead: ask.running = true }
    }
}
