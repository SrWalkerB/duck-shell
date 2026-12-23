import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: dock
    WlrLayershell.namespace: "dock"
    anchors { left: true; right: true; bottom: true }
    implicitHeight: bg.height + 260
    // Começa sem reservar espaço: o Quickshell perde a mudança feita enquanto a janela ainda está nascendo, e valeria o tamanho errado.
    property bool settled: false
    Timer { running: dock.width > 0 && !dock.settled; interval: 150; onTriggered: dock.settled = true }
    exclusiveZone: settled && Store.data.dockHide === "never" ? bg.height + 24 : 0
    color: "transparent"
    mask: Region { Region { item: dock.away ? strip : bg } Region { item: dock.peek ? strip : null } Region { item: dock.peek ? gap : null } Region { item: pv.visible ? pv : null } }
    Loader { Component.onCompleted: setSource("BlurOn.qml", { win: dock, a: bg, b: pv }) }

    // Fixados e abertos, uma vez cada, na ordem escolhida. Com nomes, cada janela aberta tem o seu lugar.
    readonly property var apps: {
        const ids = [...new Set([...Store.data.pinned, ...Windows.list.map(w => w.appId)])], order = Store.data.order, names = Store.data.dockNames;
        const rank = id => { const i = order.indexOf(id); return i < 0 ? 1e4 : i; };
        const list = ids.map((id, i) => ({ id, i, windows: Windows.list.filter(w => w.appId === id) })).filter(a => a.windows.length || Apps.find(a.id)).sort((a, b) => rank(a.id) - rank(b.id) || a.i - b.i);
        return [].concat(...list.map(a => names && a.windows.length ? a.windows.map(w => ({ id: a.id, key: w.uuid, windows: [w] })) : [{ id: a.id, key: a.id, windows: a.windows }]));
    }
    // Tudo sempre cabe: primeiro os nomes encurtam, depois os ícones diminuem.
    readonly property int named: Store.data.dockNames ? apps.filter(a => a.windows.length).length : 0
    readonly property int room: width - 48 - 24 - 28 - 1 - 16 - named * 16
    readonly property int size: Math.max(20, Math.min(Theme.iconSize, Math.floor(room / (apps.length + 1)) - 14 - (named ? 24 : 0)))
    readonly property int nameWidth: named ? Math.max(24, Math.min(150, Math.floor((room - (apps.length + 1) * (size + 14)) / named))) : 0

    function report() { const l = []; for (let i = 0; i < rep.count; i++) { const o = rep.itemAt(i); if (o) l.push([o.modelData.key, o.modelData.id, Math.round(o.mapToItem(null, o.width / 2, 0).x)]); } l.sort((a, b) => a[2] - b[2]); Ui.dock = l; }

    // ---- arrastar para mudar a ordem
    // Durante o arraste a lista fica parada e os ícones só são desenhados em outro lugar; ela muda uma vez, ao soltar.
    property var sorting: []        // chaves na ordem de agora
    readonly property var slots: { const s = {}; let x = 0; for (const k of sorting) { s[k] = x; x += (itemOf(k)?.width ?? 0) + row.spacing; } return s; }
    property string held
    property real heldX             // onde o canto do ícone deve ficar, dentro da fileira
    property real heldY
    property real grip
    function itemOf(key) { for (let i = 0; i < rep.count; i++) if (rep.itemAt(i)?.modelData.key === key) return rep.itemAt(i); return null; }
    function grab(key, x) { if (landing.running) landing.complete(); Ui.close(); shownApp = ""; hover = ""; opening.stop(); sorting = apps.map(a => a.key); held = key; grip = x; }
    function drag(x, dy) {
        const me = itemOf(held); if (!me) return;
        const others = sorting.filter(k => k !== held), end = others.reduce((s, k) => s + (itemOf(k)?.width ?? 0) + row.spacing, 0);
        heldX = Math.max(-6, Math.min(end + 6, x - bg.x - row.x - grip)); heldY = Math.max(-14, Math.min(6, dy * .25));
        let best = 0, bd = 1e9, at = 0; // o lugar cujo canto está mais perto do ícone na mão
        for (let i = 0; i <= others.length; i++) { const d = Math.abs(at - heldX); if (d < bd) { bd = d; best = i; } at += (itemOf(others[i])?.width ?? 0) + row.spacing; }
        if (sorting.indexOf(held) !== best) { others.splice(best, 0, held); sorting = others; }
    }
    function drop(keep) { if (!held || landing.running) return; if (!keep) sorting = apps.map(a => a.key); landing.keep = keep; landing.start(); }
    ParallelAnimation {
        id: landing
        property bool keep
        NumberAnimation { target: dock; property: "heldX"; to: dock.slots[dock.held] ?? 0; duration: Theme.ms(170); easing.type: Easing.OutCubic }
        NumberAnimation { target: dock; property: "heldY"; to: 0; duration: Theme.ms(170); easing.type: Easing.OutCubic }
        onFinished: {
            const now = [...new Set(dock.sorting.map(k => dock.apps.find(a => a.key === k)?.id).filter(k => k))]; dock.held = ""; dock.sorting = [];
            if (!keep) return; // só troca de lugar quem está à vista; o resto da lista continua onde estava
            const full = [...Store.data.order, ...now.filter(i => !Store.data.order.includes(i))]; let i = 0;
            Store.data.order = full.map(k => now.includes(k) ? now[i++] : k);
        }
    }
    WlrLayershell.keyboardFocus: held ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None // só para o Esc cancelar
    Item { focus: true; Keys.onEscapePressed: dock.drop(false) }

    function menu(app, it) {
        const e = Apps.find(app.id), L = app.windows, pin = Store.data.pinned.includes(app.id), make = (e?.actions ?? []).find(a => a.id === "new-window"), items = [];
        if (e) items.push({ icon: L.length ? "plus" : "window", text: L.length ? qsTr("Nova janela") : qsTr("Abrir"), run: () => Apps.launch(e, make) });
        if (e) [...(e.actions ?? [])].filter(a => a !== make).slice(0, 4).forEach(a => items.push({ icon: "spark", text: a.name, run: () => Apps.launch(e, a) }));
        if (e) items.push(null, { icon: "pin", text: pin ? qsTr("Tirar da dock") : qsTr("Fixar na dock"), run: () => Store.data.pinned = pin ? Store.data.pinned.filter(i => i !== app.id) : [...Store.data.pinned, app.id] });
        if (L.length === 1) items.push(null, ...Windows.menu(L[0])); else if (L.length) items.push(null, { icon: "x", text: qsTr("Fechar %1 janelas").arg(L.length), bad: true, run: () => L.forEach(w => Windows.close(w)) });
        openMenu(items, it);
    }
    function openMenu(items, it) { shownApp = ""; hover = ""; opening.stop(); const p = it.mapToItem(null, it.width / 2, 0); Ui.menu = { from: "dock", items, up: true, x: p.x, y: (dock.screen?.height ?? 0) - bg.height - 24, screen: dock.screen }; }
    function trigger(app, button) {
        Ui.close();
        const entry = Apps.find(app.id);
        if (button === Qt.MiddleButton || !app.windows.length) { Apps.launch(entry); return; }
        if (app.windows.length > 1) { open(app.key); return; }
        const w = app.windows[0]; hover = ""; w.active && !w.minimized ? Windows.toggleMinimized(w) : Windows.activate(w);
    }

    // Miniaturas: abrem depois de uma pequena espera e seguem o mouse de um app para outro.
    property string shownApp
    property string hover
    readonly property var shownWindows: apps.find(a => a.key === shownApp)?.windows ?? []
    function open(id) { closing.stop(); shownApp = id; }
    onHoverChanged: { if (held || Ui.menu) return; if (hover && apps.find(a => a.key === hover)?.windows.length) { closing.stop(); opening.interval = shownApp ? 60 : 240; opening.restart(); } else { opening.stop(); closing.restart(); } }
    Timer { id: opening; onTriggered: dock.open(dock.hover) }
    Timer { id: closing; interval: 220; onTriggered: if (!pv.hovered) dock.shownApp = "" }

    // Esconder: 'max' some com janela maximizada, 'auto' só aparece com o mouse na borda.
    property bool peek: false
    readonly property bool away: !peek && !shownApp && !held && Ui.menu?.from !== "dock" && (Store.data.dockHide === "auto" || (Store.data.dockHide === "max" && Windows.maximized))
    HoverHandler { id: over; onHoveredChanged: peeking.restart() }
    Timer { id: peeking; interval: over.hovered ? 90 : 320; onTriggered: dock.peek = over.hovered }
    Item { id: strip; anchors { left: parent.left; right: parent.right; bottom: parent.bottom } height: 2 }
    // O vão entre a dock e a borda também conta: sem ele, o ponteiro parado na borda ficava "fora" e a dock sumia e voltava, perdendo cliques.
    Item { id: gap; x: bg.x; width: bg.width; y: bg.y; height: parent.height - y }

    Preview {
        id: pv
        readonly property Item anchorItem: { for (let i = 0; i < rep.count; i++) if (rep.itemAt(i)?.modelData.key === dock.shownApp) return rep.itemAt(i); return null; }
        visible: opacity > 0 && windows.length > 0
        opacity: dock.shownWindows.length ? 1 : 0
        maxWidth: dock.width - 24
        x: anchorItem ? Math.max(12, Math.min(dock.width - width - 12, bg.x + row.x + anchorItem.x + anchorItem.width / 2 - width / 2)) : x
        y: bg.y - height - 10
        Binding on windows { when: dock.shownWindows.length > 0; value: dock.shownWindows; restoreMode: Binding.RestoreNone }
        onHoveredChanged: hovered ? closing.stop() : closing.restart()
        onPicked: w => { dock.shownApp = ""; dock.hover = ""; Windows.activate(w); }
        onMenuAsked: (w, item) => dock.openMenu(Windows.menu(w), item)
        Behavior on opacity { NumberAnimation { duration: Theme.ms(130) } }
        Behavior on x { enabled: pv.opacity === 1; NumberAnimation { duration: Theme.ms(160); easing.type: Easing.OutCubic } }
    }

    Glass {
        id: bg
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height - height - 14 + (dock.away ? height + 24 : 0)
        width: row.width + 24; height: dock.size + 32; radius: 24
        Behavior on y { NumberAnimation { duration: Theme.ms(240); easing.type: Easing.OutCubic } }
        Behavior on width { NumberAnimation { duration: Theme.ms(180); easing.type: Easing.OutCubic } }
        Row {
            id: row
            anchors.centerIn: parent
            spacing: 8
            Repeater {
                id: rep
                model: ScriptModel { values: dock.apps; objectProp: "key" }
                DockIcon {
                    id: it
                    required property var modelData
                    readonly property var entry: Apps.find(modelData.id)
                    icon: entry?.icon ?? modelData.id
                    label: nameWidth ? windows[0]?.title || Apps.name(entry) || modelData.id : (Apps.name(entry) || modelData.id)
                    windows: modelData.windows; size: dock.size; opening: !windows.length && Apps.starting === modelData.id; nameWidth: windows.length ? dock.nameWidth : 0; movable: true
                    held: dock.held === modelData.key; z: held ? 2 : 0
                    transform: Translate {
                        x: it.held ? dock.heldX - it.x : dock.held ? (dock.slots[it.modelData.key] ?? it.x) - it.x : 0; y: it.held ? dock.heldY : 0
                        Behavior on x { enabled: dock.held !== "" && !it.held; NumberAnimation { duration: Theme.ms(190); easing.type: Easing.OutCubic } }
                    }
                    onHoveredChanged: hovered ? dock.hover = modelData.key : dock.hover === modelData.key && (dock.hover = "")
                    onClicked: e => dock.trigger(modelData, e.button)
                    onMenuAsked: dock.menu(modelData, it)
                    onGrabbed: x => dock.grab(modelData.key, x)
                    onDragged: (x, dy) => { if (held && !landing.running) dock.drag(x, dy); }
                    onDropped: dock.drop(true)
                    function publish() { windows.forEach(w => Windows.publish(w, it)); dock.report(); }
                    onWindowsChanged: Qt.callLater(publish)
                    readonly property real spot: bg.x + row.x + x // a fileira se centraliza de novo quando um ícone entra ou sai
                    onSpotChanged: settle.restart()
                    Timer { id: settle; interval: 300; running: true; onTriggered: it.publish() }
                }
            }
            Rectangle { width: 1; height: 40; color: Theme.line; anchors.verticalCenter: parent.verticalCenter }
            DockIcon {
                id: trash
                visible: Apps.files; icon: Desktop.trashIcon; label: qsTr("Lixeira"); size: dock.size; target: bin.containsDrag && (Desktop.chosen.length > 0 || !Desktop.moving.length)
                onClicked: Desktop.open("trash:///")
                onMenuAsked: dock.openMenu([{ icon: "folder", text: qsTr("Abrir"), run: () => Desktop.open("trash:///") }, { icon: "trash", text: qsTr("Esvaziar a lixeira"), bad: true, off: !Desktop.trashFull, run: () => Desktop.empty() }], trash)
                DropArea { id: bin; anchors.fill: parent; onDropped: e => { if (Desktop.moving.length) Desktop.trash(Desktop.moving); else if (e.hasUrls) Desktop.trashUrls(e.urls); e.accept(Qt.MoveAction); } }
            }
            Item {
                width: 28; height: row.height; Accessible.role: Accessible.Button; Accessible.name: qsTr("Mostrar a área de trabalho")
                Rectangle { anchors.centerIn: parent; width: 28; height: 40; radius: 10; color: sd.containsMouse ? Theme.hover : "transparent"; Icon { anchors.centerIn: parent; size: 20; path: "M3.500 5h17v14h-17zM9 10.500l3 3 3-3" } }
                MouseArea { id: sd; anchors.fill: parent; hoverEnabled: true; onClicked: Windows.toggleDesktop() }
            }
        }
    }

    // Nome do app quando não há miniatura.
    readonly property Item tipItem: { for (let i = 0; i < rep.count; i++) { const o = rep.itemAt(i); if (o && o.hovered && !o.windows.length && !dock.held) return o; } return null; }
    Rectangle {
        visible: dock.tipItem !== null && !dock.shownApp
        x: dock.tipItem ? bg.x + row.x + dock.tipItem.x + dock.tipItem.width / 2 - width / 2 : 0
        y: bg.y - height - 10
        width: tipText.width + 22; height: 32; radius: 10; color: "#241318"
        Text { id: tipText; anchors.centerIn: parent; text: dock.tipItem?.label ?? ""; textFormat: Text.PlainText; color: "#fff"; font { family: Theme.font; pixelSize: 13; weight: Font.Medium } }
    }
}
