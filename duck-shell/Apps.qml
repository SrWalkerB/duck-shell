pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Apps instalados. A lista chega um pouco depois do shell; ler "count" faz quem usa se atualizar quando ela muda.
Singleton {
    // Os nossos mudam de nome junto com o idioma do shell; os dos outros vêm no idioma da sessão.
    function name(e) { return e?.id === "duck-settings" ? qsTr("Configurações") : e?.name ?? ""; }
    readonly property int count: DesktopEntries.applications.values.length
    function find(id) { return count > 0 && id ? DesktopEntries.heuristicLookup(id) : null; }
    readonly property var visible: count > 0 ? [...DesktopEntries.applications.values].filter(e => !e.noDisplay && !foreign.includes(e.id)).sort((a, b) => name(a).localeCompare(name(b))) : []
    // Ficam fora: ferramentas feitas para um desktop só, como as configurações do GNOME ou do KDE; as peças do foot, que não abrem nada sozinhas;
    // e, no Arch, as ferramentas de programação que o KWin traz junto. Se a pessoa instalar uma delas por conta própria, ela aparece.
    property var foreign: []
    onCountChanged: only.running = true
    Process {
        id: only
        command: ["sh", "-c", 'IFS=:; for d in ${XDG_DATA_HOME:-$HOME/.local/share}:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}; do cd "$d/applications" 2>/dev/null && grep -rlE "^OnlyShowIn=." --include=*.desktop .; done; printf "./%s.desktop\\n" foot-server footclient; command -v pacman >/dev/null && cd /usr/share/applications && for a in assistant designer linguist qdbusviewer qv4l2 qvidcap; do [ -e $a.desktop ] && pacman -Qqd "$(pacman -Qqo $PWD/$a.desktop)" >/dev/null 2>&1 && echo ./$a.desktop; done; true']
        stdout: StdioCollector { onStreamFinished: foreign = text.split("\n").filter(l => l).map(l => l.slice(2, -8).replace(/\//g, "-")) }
    }
    // Cada app abre separado do shell: reiniciar o shell não fecha nada e dá para saber a memória de cada um.
    function launch(e, action) { // action: uma opção do próprio app, como "Nova janela privada"
        if (!e) return;
        if (e.id === "duck-settings") return Ui.openSettings();
        if (e.id === "duck-welcome") return Ui.openWelcome();
        if (e.runInTerminal && !terminal) return asking = true;
        run(e, e.runInTerminal ? [...inside(terminal), ...(action ?? e).command] : (action ?? e).command, e.workingDirectory);
    }
    property string starting // app que acabou de ser pedido; o ícone dele pulsa até a janela chegar
    Timer { id: patience; interval: 8000; onTriggered: starting = "" }
    Connections { target: Windows; function onListChanged() { if (starting && Windows.list.some(w => w.appId === starting || find(w.appId)?.id === starting)) starting = ""; } }
    function run(e, command, dir) {
        starting = e.id; patience.restart();
        const name = e.id.replace(/[^A-Za-z0-9:_.]/g, c => "\\x" + c.charCodeAt(0).toString(16).padStart(2, "0"));
        Quickshell.execDetached({ command: ["systemd-run", "--user", "--scope", "--quiet", "--collect", "--slice=app.slice", `--unit=app-duck-${name}-${Date.now()}.scope`, ...command], workingDirectory: dir || Quickshell.env("HOME") });
    }

    // ---- terminal: o escolhido nas Configurações; sem escolha, o que estiver na dock; sem ele, o primeiro da lista.
    readonly property var terminals: visible.filter(e => (e.categories ?? []).includes("TerminalEmulator") && !["foot-server", "footclient"].includes(e.id))
    readonly property var terminal: terminals.find(e => e.id === Store.data.terminal) ?? Store.data.pinned.map(id => terminals.find(e => e.id === id)).find(e => e) ?? terminals[0] ?? null
    property bool asking: false // a pessoa pediu um terminal e não há nenhum
    function program(e) { return e.command[0].endsWith("flatpak") ? [...e.command] : [e.command[0]]; }
    function inside(e) { // como cada um recebe o programa que vai rodar dentro dele
        const p = program(e), n = p[0].split("/").pop();
        return [...p, ...(n === "wezterm" ? ["start", "--"] : ["ptyxis", "gnome-terminal", "kgx", "flatpak"].includes(n) ? ["--"] : ["-e"])];
    }
    function openTerminal(dir) {
        const e = terminal; if (!e) { asking = true; return; }
        const to = dir || Quickshell.env("HOME"), p = program(e), n = p[0].split("/").pop();
        // Estes abrem pelo programa que já está rodando, então a pasta precisa ir escrita.
        const how = { ptyxis: ["--new-window", "-d", to], "gnome-terminal": ["--working-directory=" + to], kgx: ["--working-directory=" + to], ghostty: ["--working-directory=" + to] }[n];
        run(e, how ? [...p, ...how] : [...e.command], to);
    }
    function installTerminal() { asking = false; hoped = true; Ui.say("terminal", qsTr("Instalando o terminal")); Starter.install(["terminal"]); }
    property bool hoped: false // pediram um terminal para usar agora: abre assim que instalar
    Connections { target: Starter; function onFinished(ids, error) { if (!hoped || !ids.includes("terminal")) return; hoped = false; if (!error) fresh.start(); } }
    Timer { id: fresh; property int tries: 0; interval: 500; repeat: true; onTriggered: if (terminal || ++tries > 20) { stop(); tries = 0; if (terminal) openTerminal(); } }
    readonly property bool files: visible.some(e => (e.categories ?? []).includes("FileManager"))
    function icon(id) { return Quickshell.iconPath(find(id)?.icon ?? id, "application-x-executable"); }
}
