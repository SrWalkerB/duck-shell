//@ pragma UseQApplication
//@ pragma IconTheme Papirus
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Polkit
import Duck

ShellRoot {
    Variants {
        model: Quickshell.screens
        Scope {
            id: per
            required property var modelData
            Wallpaper { screen: per.modelData }
            TopBar { screen: per.modelData }
            Dock { screen: per.modelData }
        }
    }
    // Cada painel só existe, e só ocupa memória, enquanto está aberto.
    LazyLoader { active: Ui.open !== "" && Ui.open !== "power"; component: Panels {} }
    LazyLoader { active: Ui.open === "power"; component: PowerDialog {} }
    LazyLoader { active: Ui.settings !== ""; component: Settings {} }
    LazyLoader { active: Ui.welcome; component: Welcome {} }
    Timer { interval: 1500; running: true; onTriggered: if (Store.ready && !Store.data.welcomed) Ui.openWelcome() } // só no primeiro uso
    Binding { target: Share; property: "helper"; value: Quickshell.shellPath("lib/duck-cast") }
    PolkitAgent { id: polkit }
    LazyLoader { active: polkit.isActive; component: AuthDialog { flow: polkit.flow } }
    LazyLoader { active: Share.request.app !== undefined; component: SharePicker {} }
    LazyLoader { active: Notices.toasts.length > 0 && !["quick", "back", "cal"].includes(Ui.open); component: Toasts {} }
    LazyLoader { id: osd; property bool on: false; active: on; component: Osd {} }
    Timer { id: osdOff; interval: 1300; onTriggered: osd.on = false }
    Connections { target: Sound; function onChanged() { if (Ui.open !== "quick") { osd.on = true; osdOff.restart(); } } }
    LazyLoader { active: Ui.said !== null; component: Say {} }
    LazyLoader { active: Ui.capture !== ""; component: Variants { model: Quickshell.screens; Capture { required property var modelData; screen: modelData } } }
    LazyLoader { active: Ui.search; component: Search {} }
    LazyLoader { active: Screens.trial !== null; component: KeepScreen {} }
    LazyLoader { active: Apps.asking; component: NoTerminal {} }
    LazyLoader { active: Desktop.emptying; component: EmptyTrash {} }
    LazyLoader { active: Desktop.doubts.length > 0; component: Trust {} }
    LazyLoader { active: Session.leaving !== ""; component: Leave {} }
    LazyLoader { active: Files.jobs.length > 0; component: Copies {} }
    LazyLoader { active: Disks.asking !== null; component: UnlockDisk {} }
    LazyLoader { active: Windows.frozen !== null; component: Frozen {} }
    LazyLoader { active: Ui.menu !== null; component: Menu {} }
    Idle { id: idle }
    Heart {}
    // Um minuto de pé: esta versão funciona e vira a reserva (system/run.sh).
    Timer { interval: 60000; running: true; onTriggered: Quickshell.execDetached(["sh", "-c", 'exec sh "${XDG_DATA_HOME:-$HOME/.local/share}/duck-run.sh" ok']) }
    // Voltando de uma queda, conta o que houve.
    Process {
        id: back
        running: true; command: ["sh", "-c", 'f=$XDG_RUNTIME_DIR/duck-back; cat "$f" 2>/dev/null && rm -f "$f"']
        stdout: StdioCollector { onStreamFinished: { const t = { shell: [qsTr("O Duck Shell caiu e voltou"), qsTr("Seus apps continuam abertos.")], kwin: [qsTr("A sessão caiu e voltou"), qsTr("Os apps que estavam abertos podem ter fechado.")], old: [qsTr("Voltei para a versão anterior do Duck Shell"), qsTr("A mais nova não estava abrindo.")] }[text.trim()]; if (t) { tell.command = ["notify-send", "-a", "Duck Shell", "-i", "dialog-warning", "-A", "ver=" + qsTr("Ver detalhes"), ...t]; tell.running = true; } } }
    }
    Process { id: tell; stdout: StdioCollector { onStreamFinished: if (text.trim() === "ver") Ui.openSettings("problems") } }
    readonly property bool keys: Actions.ready // registra os atalhos desde o começo
    readonly property bool ready: Session.user !== "" // liga o tema e a luz noturna desde o começo

    // Usado pelos testes: qs -p duck-shell ipc call duck state
    IpcHandler {
        target: "duck"
        function state(): string { return JSON.stringify({ desktop: Windows.desktop, windows: Windows.list.map(w => ({ app: w.appId, title: w.title, active: w.active, minimized: w.minimized })) }); }
        function go(i: int): string { Windows.goDesktop(i); return JSON.stringify(Windows.desktops); }
        function open(name: string, page: string): string { if (name === "welcome") { Ui.openWelcome(); return "welcome"; } if (name === "settings") { Ui.openSettings(page); return Ui.settings; } Ui.show(name, Quickshell.screens[0], page); return Ui.open; }
        function close(): void { Ui.close(); }
        function act(id: string): void { Actions.run(id); }
        function status(): string { return JSON.stringify({ open: Ui.open, page: Ui.page, settings: Ui.settings, net: Net.label, wifi: Net.list, vol: Sound.volume, muted: Sound.muted, outs: Sound.outs.map(Sound.label), layouts: Session.layouts, layout: Session.layout, notices: Notices.list.map(n => n.summary), toasts: Notices.toasts.length, background: Background.list, units: Background.units, dnd: Store.data.dnd, night: Store.data.night, dark: Store.data.dark, apps: Apps.visible.map(a => a.id), sharing: Share.active, asking: polkit.isActive, polkit: polkit.isRegistered }); }
        function probe(): string { return JSON.stringify({ welcome: Ui.welcome, missing: Starter.missing.map(k => k.id), installing: Starter.busy, installError: Starter.error, disks: Disks.shown, asking: Disks.asking?.name ?? "", blur: Theme.blur, frozen: Windows.frozen?.name ?? "", held: Power.holders, power: [Store.data.blankAfter, Store.data.suspendAfter, Store.data.askPassword, Store.data.powerKey, ...idle.now], said: Ui.said?.text ?? "", capture: Ui.capture, search: Ui.search, menu: (Ui.menu?.items ?? []).filter(i => i).map(i => i.text), can: (Ui.menu?.items ?? []).filter(i => i && !i.off).map(i => i.text), sel: Desktop.sel, cells: Desktop.cells, grid: [Desktop.cols, Desktop.rows], naming: Desktop.naming, trial: Screens.trial !== null, emptying: Desktop.emptying, doubts: Desktop.doubts.map(d => d.command), leaving: Session.leaving, unsaved: Session.unsaved, jobs: Files.jobs, noTerminal: Apps.asking, terminals: Apps.terminals.map(e => e.id), terminal: Apps.terminal?.id ?? "", dock: Ui.dock, screens: Displays.list.map(d => ({ mode: d.modes[d.mode], scale: d.scale })) }); }
        function put(path: string, dir: string, move: bool): void { Files.put([Qt.url("file://" + path)], dir, move); }
        function hide(mode: string): void { Store.data.dockHide = mode; }
    }
}
