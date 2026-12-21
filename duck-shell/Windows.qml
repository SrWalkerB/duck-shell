pragma Singleton
import QtQuick
import QtQml
import Quickshell
import Duck

// Janelas e áreas de trabalho, lidas do KWin pelo nosso módulo (pasta module/).
Singleton {
    id: root
    property var list: []
    readonly property var desktops: kwin.desktops
    readonly property int desktop: Math.max(0, kwin.desktops.indexOf(kwin.desktop))
    readonly property bool maximized: list.some(w => w.maximized && !w.minimized && w.here)

    function goDesktop(i) { if (i >= 0 && i < desktops.length) kwin.goDesktop(desktops[i]); }
    function toggleDesktop() { kwin.showingDesktop = !kwin.showingDesktop; }
    function activate(w) { w.win?.activate(); }
    function toggleMinimized(w) { w.win?.minimize(!w.minimized); }
    function close(w) { w.win?.close(); }
    // Quantas áreas existem, de 1 a 4. As janelas de uma área tirada vão para a vizinha.
    function setCount(n) {
        const to = ["busctl", "--user", "call", "org.kde.KWin", "/VirtualDesktopManager", "org.kde.KWin.VirtualDesktopManager"];
        for (let i = desktops.length; i < n; i++) Quickshell.execDetached([...to, "createDesktop", "us", String(i), `Área ${i + 1}`]);
        for (let i = desktops.length - 1; i >= n; i--) Quickshell.execDetached([...to, "removeDesktop", "s", desktops[i]]);
    }
    function moveTo(w, i) { w.win?.moveTo(desktops[i]); }
    // O que dá para fazer com uma janela, para os menus da dock e das miniaturas.
    function menu(w) {
        const at = desktops.findIndex(d => w.win?.desktops.includes(d));
        return [{ icon: "desk", text: w.minimized ? "Restaurar" : "Minimizar", run: () => toggleMinimized(w) }, { icon: "screen", text: w.maximized ? "Voltar ao tamanho de antes" : "Maximizar", run: () => { if (w.minimized) toggleMinimized(w); w.win?.maximize(!w.maximized); } },
            ...(desktops.length > 1 ? [null, ...desktops.map((d, i) => ({ icon: "fwd", text: `Mandar para a área ${i + 1}`, off: i === at, run: () => moveTo(w, i) }))] : []), null, { icon: "x", text: "Fechar", bad: true, run: () => close(w) }];
    }
    // Diz ao KWin para onde a janela encolhe ao minimizar.
    function publish(w, item) { w.win?.setIcon(item); }

    readonly property var kwin: WindowList
    Instantiator {
        id: inst
        model: ScriptModel { values: kwin.windows }
        delegate: QtObject {
            required property var modelData
            readonly property var win: modelData
            readonly property string uuid: win?.uuid ?? ""
            readonly property string appId: win?.pid === Quickshell.processId ? "duck-settings" : Apps.find(win?.appId)?.id ?? win?.appId ?? ""
            readonly property string title: win?.title ?? ""
            readonly property bool active: win?.active ?? false
            readonly property bool minimized: win?.minimized ?? false
            readonly property bool maximized: win?.maximized ?? false
            readonly property bool here: win ? win.everywhere || win.desktops.includes(kwin.desktop) : false
        }
        onObjectAdded: Qt.callLater(root.refresh)
        onObjectRemoved: Qt.callLater(root.refresh)
    }
    function refresh() { const l = []; for (let i = 0; i < inst.count; i++) { const o = inst.objectAt(i); if (o) l.push(o); } list = l; }
}
