import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Widgets
import Duck

// Os ícones da área de trabalho na tela: escolher, arrastar, renomear e o menu do botão direito.
FocusScope {
    id: desk
    required property var host
    readonly property int cell: Desktop.cell
    readonly property int cols: Math.max(1, Math.floor(width / cell))
    readonly property int rows: Math.max(1, Math.floor(height / cell))
    Binding { target: Desktop; property: "cols"; value: desk.cols }
    Binding { target: Desktop; property: "rows"; value: desk.rows }
    property var marks: []      // células onde o que está sendo arrastado vai cair
    property string into        // pasta ou lixeira embaixo do arraste
    property bool copying: false
    function cellAt(x, y) { return [Math.max(0, Math.min(cols - 1, Math.floor(x / cell))), Math.max(0, Math.min(rows - 1, Math.floor(y / cell)))]; }
    function keyAt(x, y) { const c = [Math.floor(x / cell), Math.floor(y / cell)]; if (x < 0 || y < 0 || x % cell < 8 || x % cell > cell - 8 || y % cell > cell - 4) return ""; for (const k in Desktop.cells) if (Desktop.cells[k][0] === c[0] && Desktop.cells[k][1] === c[1]) return k; return ""; }
    function openAll() { Desktop.sel.map(Desktop.item).filter(i => i).slice(0, 10).forEach(i => Desktop.openItem(i)); }
    function menu(e, k) {
        const p = desk.mapToItem(null, e.x, e.y), c = cellAt(e.x, e.y), can = Files.canPaste(), it = Desktop.item(k), n = Desktop.sel.length, items = [];
        if (it?.disk) {
            const d = Disks.find(it.disk); items.push({ icon: "folder", text: qsTr("Abrir"), run: () => Disks.open(it.disk) });
            if (it.folder && can) items.push({ icon: "paste", text: qsTr("Colar dentro"), run: () => Desktop.paste(it.path) });
            if (it.path) items.push({ icon: "terminal", text: qsTr("Abrir no terminal"), run: () => Apps.openTerminal(it.path) });
            items.push(null, { icon: "eject", text: qsTr("Ejetar"), off: d?.busy ?? true, run: () => Disks.eject(it.disk) });
        } else if (it?.fixed) { items.push({ icon: "folder", text: qsTr("Abrir"), run: () => Desktop.open(it.path) }); if (k !== ":trash") items.push({ icon: "terminal", text: qsTr("Abrir no terminal"), run: () => Apps.openTerminal(it.path) }); if (k === ":trash") items.push({ icon: "trash", text: qsTr("Esvaziar a lixeira"), bad: true, off: !Desktop.trashFull, run: () => Desktop.empty() }); }
        else if (it) {
            if (n > 1) items.push({ title: true, text: qsTr("%1 itens").arg(n) });
            items.push({ icon: it.folder ? "folder" : "file", text: qsTr("Abrir"), key: "Enter", run: () => desk.openAll() }, null, { icon: "cut", text: qsTr("Recortar"), key: "Ctrl X", run: () => Desktop.copy(true) }, { icon: "copy", text: qsTr("Copiar"), key: "Ctrl C", run: () => Desktop.copy(false) });
            if (n === 1 && it.folder && can) items.push({ icon: "paste", text: qsTr("Colar dentro"), run: () => Desktop.paste(it.path) });
            if (n === 1 && it.folder) items.push({ icon: "terminal", text: qsTr("Abrir no terminal"), run: () => Apps.openTerminal(it.path) });
            if (n === 1) items.push({ icon: "pen", text: qsTr("Renomear"), key: "F2", run: () => Desktop.naming = k });
            items.push(null, { icon: "trash", text: qsTr("Mover para a lixeira"), key: "Del", bad: true, run: () => Desktop.trash() });
        } else {
            items.push({ icon: "folder", text: qsTr("Nova pasta"), run: () => Desktop.make(true, c) }, { icon: "file", text: qsTr("Novo arquivo de texto"), run: () => Desktop.make(false, c) }, { icon: "paste", text: qsTr("Colar"), key: "Ctrl V", off: !can, run: () => Desktop.paste(null, c) }, { icon: "terminal", text: qsTr("Abrir no terminal"), run: () => Apps.openTerminal(Files.desktop) }, null,
                { icon: "sort", text: qsTr("Organizar por nome"), run: () => Desktop.tidy("name") }, { icon: "sort", text: qsTr("Organizar por tipo"), run: () => Desktop.tidy("type") }, null,
                { icon: "brush", text: qsTr("Papel de parede"), run: () => Ui.openSettings("look") }, { icon: "gear", text: qsTr("Configurações"), run: () => Ui.openSettings() });
        }
        Ui.menu = { items, x: p.x, y: p.y, screen: host.screen };
    }

    focus: true
    Keys.onPressed: e => {
        const ctrl = e.modifiers & Qt.ControlModifier, cur = Desktop.sel[Desktop.sel.length - 1], dir = { [Qt.Key_Left]: [-1, 0], [Qt.Key_Right]: [1, 0], [Qt.Key_Up]: [0, -1], [Qt.Key_Down]: [0, 1] }[e.key];
        if (dir) { // vai para o ícone mais perto naquela direção
            const a = Desktop.cells[cur] ?? [0, 0]; let best = "", bd = 1e9;
            for (const k in Desktop.cells) { const u = Desktop.cells[k][0] - a[0], v = Desktop.cells[k][1] - a[1], go = u * dir[0] + v * dir[1], off = Math.abs(u * dir[1]) + Math.abs(v * dir[0]); if (!cur ? go + off < bd : go > 0 && go + off * 3 < bd) { bd = go + off * (cur ? 3 : 1); best = k; } }
            if (best) Desktop.sel = [best];
        } else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) openAll();
        else if (e.key === Qt.Key_F2 && Desktop.chosen.length === 1) Desktop.naming = Desktop.chosen[0].key; // e não o último marcado, que pode ser a pasta Documentos
        else if (e.key === Qt.Key_Delete) Desktop.trash();
        else if (e.key === Qt.Key_Escape) Desktop.sel = [];
        else if (ctrl && e.key === Qt.Key_A) Desktop.sel = Object.keys(Desktop.cells);
        else if (ctrl && e.key === Qt.Key_C) Desktop.copy(false);
        else if (ctrl && e.key === Qt.Key_X) Desktop.copy(true);
        else if (ctrl && e.key === Qt.Key_V) Desktop.paste();
        else return;
        e.accepted = true;
    }

    // Um só lugar cuida do mouse: vazio seleciona com retângulo, em cima de um ícone arrasta.
    MouseArea {
        id: mouse
        property point from
        property string on
        property var keep: []
        property bool banding: false
        property bool started: false
        anchors.fill: parent; anchors.margins: -60 // o clique no vazio também vale nas bordas
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        function local(e) { return Qt.point(e.x - 60, e.y - 60); }
        onPressed: e => {
            const p = local(e), k = desk.keyAt(p.x, p.y), ctrl = e.modifiers & Qt.ControlModifier; from = p; on = k; started = banding = false;
            desk.forceActiveFocus(); Desktop.naming = "";
            if (e.button === Qt.RightButton) { if (k && !Desktop.sel.includes(k)) Desktop.sel = [k]; else if (!k) Desktop.sel = []; return desk.menu(p, k); }
            keep = ctrl ? Desktop.sel : [];
            if (!k) Desktop.sel = keep; else if (ctrl) Desktop.sel = Desktop.sel.includes(k) ? Desktop.sel.filter(x => x !== k) : [...Desktop.sel, k]; else if (!Desktop.sel.includes(k)) Desktop.sel = [k];
            if (k && !ctrl) ghost.prepare(k, p); // a imagem do arraste já fica pronta, para o arraste começar sem atraso
        }
        onPositionChanged: e => {
            if (!(e.buttons & Qt.LeftButton) || started) return;
            const p = local(e); if (!banding && Math.hypot(p.x - from.x, p.y - from.y) < 6) return;
            if (on) { if (!Desktop.sel.includes(on)) return; started = true; return ghost.start(); }
            banding = true; band.x = Math.min(p.x, from.x); band.y = Math.min(p.y, from.y); band.width = Math.abs(p.x - from.x); band.height = Math.abs(p.y - from.y);
            const hit = Object.keys(Desktop.cells).filter(k => { const x = Desktop.cells[k][0] * desk.cell + 14, y = Desktop.cells[k][1] * desk.cell + 6; return x < band.x + band.width && x + desk.cell - 28 > band.x && y < band.y + band.height && y + desk.cell - 16 > band.y; });
            Desktop.sel = [...new Set([...keep, ...hit])];
        }
        onReleased: e => { if (ghost.waiting) ghost.end(); if (e.button === Qt.LeftButton && !started && !banding && on && !(e.modifiers & Qt.ControlModifier)) Desktop.sel = [on]; banding = false; if (!started) ghost.end(); }
        onCanceled: banding = false
        onDoubleClicked: e => { if (e.button === Qt.LeftButton && on) desk.openAll(); }
    }

    // Células que vão receber o que está sendo arrastado.
    Repeater {
        model: desk.marks
        Rectangle { required property var modelData; x: modelData[0] * desk.cell + 5; y: modelData[1] * desk.cell + 3; width: desk.cell - 10; height: desk.cell - 6; radius: 16; color: "#40ffffff"; border { width: 2; color: "#b3ffffff" } }
    }
    component Face: Item {
        id: face
        property var it
        property bool on: false
        property bool target: false
        property bool naming: false
        width: desk.cell; height: desk.cell
        Rectangle { anchors { fill: parent; margins: 4 } radius: 14; color: face.target ? Qt.alpha(Theme.accent, .75) : face.on ? Qt.alpha(Theme.accent, .5) : "transparent"; border { width: face.on || face.target ? 1 : 0; color: "#66ffffff" } }
        IconImage { visible: !pic.visible; anchors.horizontalCenter: parent.horizontalCenter; y: 10; implicitSize: 50; source: face.it ? Quickshell.iconPath(face.it.icon, face.it.plain) : "" }
        ClippingRectangle {
            id: pic
            visible: face.it?.image === true && img.status === Image.Ready
            anchors.horizontalCenter: parent.horizontalCenter; y: 12; width: Math.min(76, 46 * Math.max(.5, img.implicitWidth / Math.max(1, img.implicitHeight))); height: 46; radius: 6; color: "transparent"
            Image { id: img; anchors.fill: parent; source: face.it?.image ? "file://" + face.it.path.split("/").map(encodeURIComponent).join("/") : ""; sourceSize.height: 92; fillMode: Image.PreserveAspectCrop; asynchronous: true; cache: false }
        }
        RectangularShadow { visible: !face.naming; x: name.x + (name.width - width) / 2; y: name.y + 1; width: name.contentWidth + 2; height: name.contentHeight; radius: 8; blur: 14; color: "#80200810" } // deixa o nome legível em qualquer foto
        Text {
            id: name
            visible: !face.naming
            x: 8; y: 65; width: parent.width - 16; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.Wrap; maximumLineCount: 2; elide: Text.ElideRight; textFormat: Text.PlainText
            text: face.it?.name ?? ""; color: "#fff"; font { family: Theme.font; pixelSize: 13; weight: Font.DemiBold }
        }
    }
    Repeater {
        id: rep
        model: ScriptModel { values: Desktop.items.filter(i => Desktop.cells[i.key]); objectProp: "key" }
        Face {
            id: icon
            required property var modelData
            readonly property string key: modelData.key
            readonly property var at: Desktop.cells[key] ?? [0, 0]
            it: Desktop.item(key) ?? modelData; on: Desktop.sel.includes(key); target: desk.into === key; naming: Desktop.naming === key
            x: at[0] * desk.cell; y: at[1] * desk.cell
            opacity: Desktop.moving.includes(key) ? .35 : Desktop.cut.includes(modelData.path) ? .5 : 1
            property bool still: true // sem deslizar na primeira vez que aparece
            Component.onCompleted: Qt.callLater(() => { if (icon) icon.still = false; })
            Behavior on x { enabled: !icon.still; NumberAnimation { duration: Theme.ms(200); easing.type: Easing.OutCubic } }
            Behavior on y { enabled: !icon.still; NumberAnimation { duration: Theme.ms(200); easing.type: Easing.OutCubic } }
            Accessible.role: Accessible.Button; Accessible.name: it?.name ?? ""
            Loader {
                active: icon.naming; x: -6; y: 62; width: parent.width + 12; height: 32; z: 5
                sourceComponent: Rectangle {
                    id: box
                    property bool over: false
                    function save(soft) { if (over) return; const why = Desktop.rename(icon.key, edit.text); if (why && !soft) { Ui.say("info", why); return shake.restart(); } over = true; Desktop.naming = ""; desk?.forceActiveFocus(); }
                    radius: 9; color: Theme.window; border { width: 2; color: Theme.accent }
                    SequentialAnimation { id: shake; loops: 2; NumberAnimation { target: box; property: "x"; to: 7; duration: 50 } NumberAnimation { target: box; property: "x"; to: -7; duration: 50 } onStopped: box.x = 0 }
                    TextInput {
                        id: edit
                        anchors { fill: parent; leftMargin: 8; rightMargin: 8 } verticalAlignment: TextInput.AlignVCenter; clip: true; selectByMouse: true
                        text: icon.it.name; color: Theme.ink; selectionColor: Theme.accent; selectedTextColor: "#fff"; font { family: Theme.font; pixelSize: 13 }
                        Component.onCompleted: { forceActiveFocus(); const dot = icon.it.folder ? -1 : text.lastIndexOf("."); select(0, dot > 0 ? dot : text.length); }
                        Keys.onReturnPressed: box.save(false) // tratado aqui para o Enter não seguir e abrir o arquivo
                        Keys.onEnterPressed: box.save(false)
                        Keys.onEscapePressed: { box.over = true; Desktop.naming = ""; desk?.forceActiveFocus(); }
                        onActiveFocusChanged: if (!activeFocus) box.save(true)
                        Component.onDestruction: box.save(true)
                    }
                }
            }
        }
    }
    Face { visible: Desktop.rest > 0; x: (desk.cols - 1) * desk.cell; y: (desk.rows - 1) * desk.cell; it: ({ name: qsTr("Mais %1").arg(Desktop.rest), icon: "folder", plain: "folder" }); TapHandler { onTapped: Desktop.open(Files.desktop) } }
    Rectangle { id: band; visible: mouse.banding; color: Qt.alpha(Theme.accent, .22); border { width: 1; color: "#b3ffffff" } }

    // ---- arrastar. É o arraste do sistema, então vale também entre a área de trabalho e o app Arquivos.
    Item {
        id: ghost
        property string main
        property point grab // do canto da célula principal até o mouse
        visible: false; z: -1
        width: 1; height: 1
        property var keys: []
        property var picture: null
        property bool waiting: false // o mouse já andou, mas a imagem ainda não chegou
        function prepare(k, p) {
            keys = Desktop.sel; picture = null; waiting = false;
            const C = keys.map(x => Desktop.cells[x]).filter(c => c), x0 = Math.min(...C.map(c => c[0])), y0 = Math.min(...C.map(c => c[1])), a = Desktop.cells[k];
            main = k; grab = Qt.point(p.x - a[0] * desk.cell, p.y - a[1] * desk.cell);
            x = x0 * desk.cell; y = y0 * desk.cell; width = (Math.max(...C.map(c => c[0])) - x0 + 1) * desk.cell; height = (Math.max(...C.map(c => c[1])) - y0 + 1) * desk.cell;
            copies.model = keys.map(x => ({ it: Desktop.item(x), x: (Desktop.cells[x][0] - x0) * desk.cell, y: (Desktop.cells[x][1] - y0) * desk.cell })); visible = true;
            Drag.hotSpot = Qt.point(p.x - x, p.y - y);
            grabToImage(r => { if (!keys.length) return; visible = false; picture = r; if (waiting) start(); });
        }
        function start() {
            if (!picture) { waiting = true; return; }
            waiting = false; Desktop.moving = keys; Drag.imageSource = picture.url;
            const files = keys.map(Desktop.item).filter(i => i && !i.fixed);
            Drag.mimeData = files.length ? { "text/uri-list": files.map(i => "file://" + i.path.split("/").map(encodeURIComponent).join("/")), "application/x-duck-desk": "1" } : { "application/x-duck-desk": "1" };
            Drag.active = true;
        }
        function end() { keys = []; picture = null; waiting = false; visible = false; copies.model = []; Desktop.moving = []; Drag.active = false; Drag.imageSource = ""; }
        Drag.dragType: Drag.Automatic
        Drag.supportedActions: Qt.MoveAction | Qt.CopyAction
        Drag.proposedAction: Qt.MoveAction
        Drag.onDragFinished: end()
        Repeater { id: copies; Face { required property var modelData; it: modelData.it; x: modelData.x; y: modelData.y; on: true } }
    }
    DropArea {
        id: zone
        anchors { fill: parent; margins: -60 }
        function local(e) { return Qt.point(e.x - 60, e.y - 60); }
        function aim(e) {
            const p = local(e), own = Desktop.moving.length > 0, k = desk.keyAt(p.x, p.y), it = Desktop.item(k), folder = it && (it.folder || k === ":trash") && !Desktop.moving.includes(k);
            desk.into = folder && (!own || Desktop.chosen.length > 0) ? k : "";
            const to = own ? desk.cellAt(p.x - ghost.grab.x + desk.cell / 2, p.y - ghost.grab.y + desk.cell / 2) : desk.cellAt(p.x, p.y);
            desk.marks = desk.into ? [] : Object.values(Desktop.landing(own ? Desktop.moving : ["?"], own ? ghost.main : "?", to)); return to;
        }
        onEntered: e => { if (!Desktop.moving.length && !e.hasUrls) return e.accepted = false; aim(e); }
        onPositionChanged: e => aim(e)
        onExited: { desk.marks = []; desk.into = ""; }
        onDropped: e => {
            const to = aim(e), into = desk.into, own = Desktop.moving.length > 0; desk.marks = []; desk.into = "";
            if (own) { if (into === ":trash") Desktop.trash(Desktop.moving); else if (into) { const urls = Desktop.moving.map(Desktop.item).filter(i => i && !i.fixed).map(i => "file://" + i.path.split("/").map(encodeURIComponent).join("/")), dir = Desktop.item(into).path; Files.put(urls, dir, Files.sameDisk(urls, dir)); } else Desktop.place(Desktop.landing(Desktop.moving, ghost.main, to)); return e.accept(Qt.MoveAction); }
            if (!e.hasUrls) return;
            const dir = into ? Desktop.item(into).path : Files.desktop, move = into === ":trash" || (e.supportedActions & Qt.MoveAction && Files.sameDisk(e.urls, dir)); // mesmo disco move, outro disco copia
            if (into === ":trash") Desktop.trashUrls(e.urls); else { Desktop.want = into ? null : to; Files.put(e.urls, dir, move); }
            e.accept(move ? Qt.MoveAction : Qt.CopyAction);
        }
    }
}
