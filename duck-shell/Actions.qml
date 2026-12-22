pragma Singleton
import QtQuick
import Quickshell
import Duck

// Tudo que o shell sabe fazer por atalho ou pela busca. Cada ação existe num lugar só.
Singleton {
    id: root
    // id: [nome, ícone, atalho de fábrica, palavras para a busca, o que fazer, aparece na busca]
    readonly property var all: ({
        search: ["Busca rápida", "search", "Meta+Space", "", () => { Ui.close(); Ui.search = !Ui.search; }, false],
        apps: ["Abrir a tela de apps", "grid", "Meta", "", () => { Ui.search = false; Ui.toggle("apps", Quickshell.screens[0]); }, false],
        quick: ["Controles rápidos", "gear", "Meta+S", "", () => Ui.toggle("quick", Quickshell.screens[0]), false],
        cal: ["Calendário e avisos", "bell", "Meta+N", "notificacoes data", () => Ui.toggle("cal", Quickshell.screens[0]), true],
        settings: ["Configurações", "gear", "Meta+I", "", () => Ui.openSettings(), false],
        files: ["Abrir os arquivos", "folder", "Meta+E", "", () => Desktop.open(Files.place("home")), false],
        terminal: ["Abrir o terminal", "terminal", "Meta+Return", "console linha de comando prompt", () => Apps.openTerminal(), true],
        shot: ["Capturar a tela", "camera", "Print", "print foto imagem pedaco janela", () => root.capture("area"), true],
        shotScreen: ["Print da tela inteira", "screen", "Shift+Print", "captura foto", () => root.now("screen"), false],
        shotWindow: ["Print da janela em uso", "window", "Alt+Print", "captura foto", () => root.now("window"), false],
        lock: ["Bloquear a tela", "lock", "", "travar sair", () => Session.lock(), true],
        power: ["Desligar, reiniciar ou sair", "power", "Ctrl+Alt+Del", "suspender encerrar", () => Ui.show("power", Quickshell.screens[0]), true],
        powerKey: ["Botão de ligar do computador", "power", "Power Off", "", () => Session.powerKey(), false],
        newFolder: ["Nova pasta na área de trabalho", "folder", "", "criar diretorio", () => Desktop.make(true), true],
        newFile: ["Novo arquivo na área de trabalho", "file", "", "criar texto documento", () => Desktop.make(false), true],
        dark: ["Trocar entre claro e escuro", "moon", "", "tema modo noite dark", () => Store.data.dark = !Store.data.dark, true],
        dnd: ["Ligar ou desligar o não perturbe", "bell", "", "avisos silencio notificacoes", () => { Store.data.dnd = !Store.data.dnd; Ui.say(Store.data.dnd ? "belloff" : "bell", Store.data.dnd ? "Não perturbe ligado" : "Não perturbe desligado"); }, true],
        night: ["Ligar ou desligar a luz noturna", "sun", "", "cor quente", () => Store.data.night = !Store.data.night, true],
        dock: ["Esconder ou mostrar a dock", "dock", "", "ocultar automatica sempre visivel mais tela", () => Store.data.dockHide = Store.data.dockHide === "never" ? "auto" : "never", true],
        showDesk: ["Mostrar a área de trabalho", "desk", "", "minimizar todas esconder janelas voltar", () => Windows.toggleDesktop(), true]
    })
    function run(id) { const a = all[id]; if (a) a[4](); else if (id.startsWith("app:")) Apps.launch(Apps.find(id.slice(4))); }
    // Teclas como a pessoa lê no teclado.
    function pretty(k) {
        const names = { Meta: "Super", Space: "Espaço", Print: "Print", PgUp: "Page Up", PgDown: "Page Down", Del: "Delete", Return: "Enter", Left: "←", Right: "→", Up: "↑", Down: "↓", Esc: "Esc", Ins: "Insert" };
        const p = k.endsWith("++") ? [...k.slice(0, -2).split("+"), "+"] : k.split("+"); return p.map(x => names[x] ?? x).join(" + ");
    }
    property bool ready: false
    Component.onCompleted: { for (const id in all) Shortcuts.add(id, all[id][0], all[id][2] ? [all[id][2]] : []); apps(); ready = true; }
    function apps() { Store.data.appKeys.forEach(id => Shortcuts.add("app:" + id, "Abrir " + (Apps.find(id)?.name ?? id), [])); }
    Connections { target: Store.data; function onAppKeysChanged() { root.apps(); } }
    Connections { target: Shortcuts; function onPressed(id) { root.run(id); } }

    // ---- print de tela
    property string wanted
    property string direct
    function capture(mode) { if (Ui.capture) return; Ui.search = false; wanted = mode; direct = ""; Shot.take(); }
    function now(what) {
        if (what === "screen") { direct = "screen"; return Shot.take(); }
        const w = Windows.list.find(w => w.active && !w.minimized); w ? Shot.saveWindow(w.uuid) : Ui.say("window", "Nenhuma janela em uso");
    }
    Connections {
        target: Shot
        function onReadyChanged() { if (!Shot.ready) return; if (root.direct) { root.direct = ""; Shot.save((Ui.screen ?? Quickshell.screens[0]).name); Shot.clear(); } else if (root.wanted) { Ui.capture = root.wanted; root.wanted = ""; } }
        function onSaved(path) { Shot.tell("Print copiado e salvo", path.split("/").pop(), path); }
        function onFailed(why) { root.wanted = root.direct = ""; Ui.say("camera", why); }
        function onAsked(action, path) { action === "folder" ? Desktop.show(path) : Desktop.open(path); }
    }
    Connections { target: Files; function onFailed(why) { Ui.say("info", why); } }
}
