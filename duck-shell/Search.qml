import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Duck
import "calc.js" as Calc

// Busca rápida no meio da tela: apps, janelas, arquivos, configurações, ações e contas.
PanelWindow {
    id: win
    screen: Ui.screen ?? Quickshell.screens[0]
    WlrLayershell.namespace: "duck-search"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    property int at: 0
    readonly property string query: input.text.trim()
    Component.onCompleted: Files.index() // a lista de arquivos só fica na memória enquanto a busca está aberta
    Component.onDestruction: Files.forget()
    function plain(s) { return (s ?? "").normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase(); }
    function copy(text) { Files.copyText(text); Ui.say("check", qsTr("%1 copiado").arg(text)); }

    // Cada resultado: { name, note, icon ou image, run, rank }. Nome que começa com o texto vem antes.
    // Refeito só quando a pesquisa muda: um título que muda sozinho, como o de um vídeo, recriava a lista e perdia o clique.
    property var found: []
    function look() { found = search(); }
    Connections { target: Files; function onIndexedChanged() { win.look(); } }
    Connections { target: Windows; function onListChanged() { win.look(); } }
    Connections { target: Disks; function onShownChanged() { win.look(); } }
    function search() {
        const q = plain(query), out = []; if (!q) return [];
        const rank = (n, extra) => { const p = plain(n); return p.startsWith(q) ? 0 : (" " + p.replace(/[.\/\-_]+/g, " ")).includes(" " + q) ? 1 : q.length > 1 && p.includes(q) ? 2 : extra && q.length > 1 && plain(extra).split(/\s+/).some(x => x.startsWith(q)) ? 3 : -1; };
        const add = (base, r, o) => { if (r >= 0) { o.rank = r * 10 + base; out.push(o); } };
        Apps.visible.forEach(e => add(0, rank(Apps.name(e), `${e.genericName ?? ""} ${(e.keywords ?? []).join(" ")}`), { name: Apps.name(e), note: qsTr("Aplicativo"), image: Quickshell.iconPath(e.icon, "application-x-executable"), run: () => Apps.launch(e) }));
        Windows.list.forEach(w => add(1, rank(w.title, Apps.find(w.appId)?.name), { name: w.title, note: w.minimized ? qsTr("Janela minimizada") : qsTr("Janela aberta"), image: Apps.icon(w.appId), run: () => Windows.activate(w) }));
        Disks.shown.forEach(d => { const im = Quickshell.iconPath(d.icon, d.plain); add(0, rank(d.name, qsTr("pendrive usb disco")), { name: d.name, note: qsTr("Pendrive ou disco externo"), image: im, run: () => Disks.open(d.id) }); add(1, rank(qsTr("Ejetar %1").arg(d.name), qsTr("tirar remover pendrive usb")), { name: qsTr("Ejetar %1").arg(d.name), note: qsTr("Ação"), icon: "eject", run: () => Disks.eject(d.id) }); });
        for (const id in Actions.all) { const a = Actions.all[id]; if (a[5]) add(2, rank(a[0], a[3]), { name: a[0], note: qsTr("Ação"), icon: a[1], run: a[4] }); }
        Pages.list.forEach(p => add(3, rank(p[1]), { name: p[1], note: qsTr("Configurações"), icon: p[2], run: () => Ui.openSettings(p[0]) }));
        Pages.items.forEach(i => add(5, rank(i[0], i[2]), { name: i[0], note: qsTr("Configurações, %1").arg(Pages.find(i[1])[1]), icon: Pages.find(i[1])[2], run: () => Pages.open(i[1], i[3]) }));
        if (Files.indexed) Files.find(query, 6).forEach(f => add(4, Math.floor(f.rank / 100), { name: f.name, note: f.dir, image: Quickshell.iconPath(f.icon, f.plain), run: () => Desktop.open(f.path) }));
        out.sort((a, b) => a.rank - b.rank);
        const url = "https://duckduckgo.com/?q=" + encodeURIComponent(query); // montado já: ao abrir, a busca não existe mais
        const sum = Calc.run(query, Qt.locale(Lang.locale).decimalPoint), list = out.slice(0, sum ? 3 : 6);
        if (sum) list.unshift({ name: sum, note: qsTr("Resultado. Enter copia"), icon: "calc", sum: true, now: true, run: () => win.copy(sum) });
        else list.push({ name: qsTr("Pesquisar \"%1\" na web").arg(query), note: qsTr("Abre no navegador"), icon: "globe", run: () => Desktop.open(url) });
        return list;
    }
    onQueryChanged: { at = 0; look(); }
    function run(i) { const r = found[i]; if (!r) return; const go = r.run; if (r.now) go(); Qt.callLater(() => { Ui.search = false; if (!r.now) Qt.callLater(go); }); }

    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; onPressed: Ui.search = false }
    Loader { Component.onCompleted: setSource("BlurOn.qml", { win: win, a: box }) }
    Glass {
        id: box
        property real shown: 0
        width: Math.min(680, parent.width - 24); height: 68 + (win.found.length ? list.implicitHeight + 17 : 0); radius: 22
        anchors.horizontalCenter: parent.horizontalCenter; y: Math.round(parent.height * .2)
        color: Theme.panel; opacity: shown; scale: .95 + .05 * shown
        NumberAnimation on shown { running: true; to: 1; duration: Theme.ms(140); easing.type: Easing.OutCubic }
        Behavior on height { NumberAnimation { duration: Theme.ms(130); easing.type: Easing.OutCubic } }
        MouseArea { anchors.fill: parent }
        Icon { x: 22; y: 21; name: "search"; size: 26; stroke: 1.8; color: Theme.accentText }
        TextInput {
            id: input
            x: 64; width: parent.width - 86; height: 68; verticalAlignment: TextInput.AlignVCenter; clip: true; focus: true; selectByMouse: true
            color: Theme.ink; selectionColor: Theme.accent; selectedTextColor: "#fff"; font { family: Theme.font; pixelSize: 22; weight: Font.Medium }
            Accessible.name: qsTr("Busca rápida")
            Component.onCompleted: forceActiveFocus()
            Label { anchors.fill: parent; verticalAlignment: Text.AlignVCenter; visible: !input.text; text: qsTr("Buscar ou fazer uma conta"); color: Theme.dim; font { pixelSize: 22; weight: Font.Medium } }
            Keys.onPressed: e => {
                const n = win.found.length, d = e.key === Qt.Key_Down || e.key === Qt.Key_Tab ? 1 : e.key === Qt.Key_Up || e.key === Qt.Key_Backtab ? -1 : 0;
                if (d && n) win.at = (win.at + d + n) % n; else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) win.run(win.at); else if (e.key === Qt.Key_Escape) Ui.search = false; else return;
                e.accepted = true;
            }
        }
        Item {
            anchors { fill: parent; topMargin: 68 }
            clip: true; visible: win.found.length > 0
            Rectangle { width: parent.width; height: 1; color: Theme.line }
            ColumnLayout {
                id: list; x: 8; y: 9; width: parent.width - 16; spacing: 0
                Repeater {
                    model: win.found
                    Rectangle {
                        id: hit
                        required property var modelData
                        required property int index
                        readonly property bool on: win.at === index
                        Layout.fillWidth: true; implicitHeight: 52; radius: 14; color: on ? Theme.accent : "transparent"
                        Accessible.role: Accessible.ListItem; Accessible.name: modelData.name
                        RowLayout {
                            anchors { fill: parent; leftMargin: 12; rightMargin: 14 } spacing: 14
                            Image { visible: hit.modelData.image !== undefined; Layout.preferredWidth: 34; Layout.preferredHeight: 34; sourceSize: Qt.size(68, 68); source: hit.modelData.image ?? "" }
                            Rectangle { visible: hit.modelData.icon !== undefined; implicitWidth: 34; implicitHeight: 34; radius: 10; color: hit.on ? "#33ffffff" : Theme.hover; Icon { anchors.centerIn: parent; name: hit.modelData.icon ?? ""; size: 19; color: hit.on ? "#fff" : Theme.ink } }
                            Label { Layout.fillWidth: true; text: hit.modelData.name; textFormat: Text.PlainText; color: hit.on ? "#fff" : Theme.ink; font { pixelSize: hit.modelData.sum ? 24 : 15; weight: hit.modelData.sum ? Font.Bold : Font.DemiBold } }
                            Label { Layout.maximumWidth: 260; text: hit.modelData.note; dim: true; elide: Text.ElideMiddle; color: hit.on ? "#fff" : Theme.dim }
                        }
                        MouseArea { anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; property point last: Qt.point(-1, -1); onPositionChanged: e => { const p = mapToItem(null, e.x, e.y); if (last.x >= 0 && (p.x !== last.x || p.y !== last.y)) win.at = hit.index; last = p; } onExited: last = Qt.point(-1, -1); onClicked: win.run(hit.index) }
                    }
                }
            }
        }
    }
}
