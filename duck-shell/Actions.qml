pragma Singleton
import QtQuick
import Quickshell
import Duck

// Tudo que o shell sabe fazer por atalho ou pela busca. Cada ação existe num lugar só.
Singleton {
    id: root
    // id: [nome, ícone, atalho de fábrica, palavras para a busca, o que fazer, aparece na busca]
    readonly property var all: ({
        search: [qsTr("Busca rápida"), "search", "Meta+Space", "", () => { Ui.menu = null; Ui.close(); Ui.search = !Ui.search; }, false],
        apps: [qsTr("Abrir a tela de apps"), "grid", "Meta", "", () => { Ui.search = false; Ui.toggle("apps", Quickshell.screens[0]); }, false],
        quick: [qsTr("Controles rápidos"), "gear", "Meta+S", "", () => Ui.toggle("quick", Quickshell.screens[0]), false],
        cal: [qsTr("Calendário e avisos"), "bell", "Meta+N", qsTr("notificacoes data"), () => Ui.toggle("cal", Quickshell.screens[0]), true],
        settings: [qsTr("Configurações"), "gear", "Meta+I", "", () => Ui.openSettings(), false],
        files: [qsTr("Abrir os arquivos"), "folder", "Meta+E", "", () => { Ui.clear(); Desktop.open(Files.place("home")); }, false],
        terminal: [qsTr("Abrir o terminal"), "terminal", "Meta+Return", qsTr("console linha de comando prompt"), () => { Ui.clear(); Apps.openTerminal(); }, true],
        shot: [qsTr("Capturar a tela"), "camera", "Print", qsTr("print foto imagem pedaco janela"), () => root.capture("area"), true],
        shotScreen: [qsTr("Print da tela inteira"), "screen", "Shift+Print", qsTr("captura foto"), () => root.now("screen"), false],
        shotWindow: [qsTr("Print da janela em uso"), "window", "Alt+Print", qsTr("captura foto"), () => root.now("window"), false],
        lock: [qsTr("Bloquear a tela"), "lock", "", qsTr("travar sair"), () => Session.lock(), true],
        power: [qsTr("Desligar, reiniciar ou sair"), "power", "Ctrl+Alt+Del", qsTr("suspender encerrar"), () => Ui.show("power", Quickshell.screens[0]), true],
        powerKey: [qsTr("Botão de ligar do computador"), "power", "Power Off", "", () => Session.powerKey(), false],
        newFolder: [qsTr("Nova pasta na área de trabalho"), "folder", "", qsTr("criar diretorio"), () => Desktop.make(true), true],
        newFile: [qsTr("Novo arquivo na área de trabalho"), "file", "", qsTr("criar texto documento"), () => Desktop.make(false), true],
        dark: [qsTr("Trocar entre claro e escuro"), "moon", "", qsTr("tema modo noite dark"), () => Store.data.dark = !Store.data.dark, true],
        dnd: [qsTr("Ligar ou desligar o não perturbe"), "bell", "", qsTr("avisos silencio notificacoes"), () => { Store.data.dnd = !Store.data.dnd; Ui.say(Store.data.dnd ? "belloff" : "bell", Store.data.dnd ? qsTr("Não perturbe ligado") : qsTr("Não perturbe desligado")); }, true],
        night: [qsTr("Ligar ou desligar a luz noturna"), "sun", "", qsTr("cor quente"), () => Store.data.night = !Store.data.night, true],
        dock: [qsTr("Esconder ou mostrar a dock"), "dock", "", qsTr("ocultar automatica sempre visivel mais tela"), () => Store.data.dockHide = Store.data.dockHide === "never" ? "auto" : "never", true],
        showDesk: [qsTr("Mostrar a área de trabalho"), "desk", "", qsTr("minimizar todas esconder janelas voltar"), () => Windows.toggleDesktop(), true]
    })
    function run(id) { const a = all[id]; if (a) a[4](); else if (id.startsWith("app:")) { Ui.clear(); Apps.launch(Apps.find(id.slice(4))); } }
    // Teclas como a pessoa lê no teclado.
    function pretty(k) {
        const names = { Meta: "Super", Space: qsTr("Espaço"), Print: "Print", PgUp: "Page Up", PgDown: "Page Down", Del: "Delete", Return: "Enter", Left: "←", Right: "→", Up: "↑", Down: "↓", Esc: "Esc", Ins: "Insert" };
        const p = k.endsWith("++") ? [...k.slice(0, -2).split("+"), "+"] : k.split("+"); return p.map(x => names[x] ?? x).join(" + ");
    }
    property bool ready: false
    Component.onCompleted: { add(); ready = true; }
    function add() { for (const id in all) Shortcuts.add(id, all[id][0], all[id][2] ? [all[id][2]] : []); apps(); }
    Connections { target: Lang; function onChanged() { if (root.ready) Qt.callLater(root.add); } }
    function apps() { Store.data.appKeys.forEach(id => Shortcuts.add("app:" + id, qsTr("Abrir %1").arg(Apps.find(id)?.name ?? id), [])); }
    Connections { target: Store.data; function onAppKeysChanged() { root.apps(); } }
    Connections { target: Shortcuts; function onPressed(id) { root.run(id); } }

    // ---- print de tela
    property string wanted
    property string direct
    function capture(mode) { if (Ui.capture) return; Ui.search = false; wanted = mode; direct = ""; Shot.take(); }
    function now(what) {
        if (Ui.capture) return; // a tela de escolha está usando as imagens
        if (what === "screen") { direct = "screen"; return Shot.take(); }
        const w = Windows.list.find(w => w.active && !w.minimized); w ? Shot.saveWindow(w.uuid) : Ui.say("window", qsTr("Nenhuma janela em uso"));
    }
    Connections {
        target: Shot
        function onReadyChanged() { if (!Shot.ready) return; if (root.direct) { root.direct = ""; Shot.save((Ui.screen ?? Quickshell.screens[0]).name); Shot.clear(); } else if (root.wanted) { Ui.capture = root.wanted; root.wanted = ""; } }
        function onSaved(path) { Shot.tell(qsTr("Print copiado e salvo"), path.split("/").pop(), path); }
        function onFailed(why) { root.wanted = root.direct = ""; Ui.say("camera", why); }
        function onAsked(action, path) { action === "folder" ? Desktop.show(path) : Desktop.open(path); }
    }
    Connections { target: Files; function onFailed(why) { Ui.say("info", why); } function onPicked(path) { Store.data.wallpaper = path; } } // a página pode já ter fechado quando a pessoa escolhe
}
