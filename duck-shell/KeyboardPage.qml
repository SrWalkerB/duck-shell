import QtQuick
import QtQuick.Layouts
import Duck

// Teclados: quais a pessoa usa, em que ordem, e a lista para adicionar outro.
ColumnLayout {
    id: page
    property bool adding: false
    property bool simple: false // nas boas-vindas: só a lista e o teste
    // Nomes que as pessoas usam e a lista do sistema não traz.
    readonly property var also: ({ "br/": qsTr("abnt abnt2 brasileiro cedilha"), "us/": "americano", "us/intl": qsTr("americano internacional acentos"), "us/alt-intl": qsTr("americano internacional acentos cedilha"), "us/altgr-intl": qsTr("americano internacional acentos"), "pt/": "portugal" })
    readonly property var common: ["br/", "us/", "us/intl", "us/alt-intl", "pt/"]
    readonly property var all: {
        if (!adding) return [];
        const id = k => k.code + "/" + k.variant, l = Keyboards.all(Lang.now).map(k => ({ id: id(k), code: k.code, variant: k.variant, name: k.name, words: plain([k.name, k.code, k.variant, also[id(k)] ?? ""].join(" ")) }));
        return [...common.map(c => l.find(k => k.id === c)).filter(k => k), ...l.filter(k => !common.includes(k.id))];
    }
    // Primeiro os nomes que começam com o que foi digitado, depois os que têm uma palavra que começa assim.
    readonly property var hits: {
        const used = Session.layouts.map(k => k.code + "/" + k.variant), q = plain(find.text).split(/\s+/).filter(w => w);
        const l = all.filter(k => !used.includes(k.id) && q.every(w => k.words.includes(w)));
        if (!q.length) return l;
        const rank = k => { const n = plain(k.name); return n.startsWith(q[0]) ? 0 : n.split(/[^a-z0-9]+/).some(w => w.startsWith(q[0])) ? 1 : 2; };
        return l.map((k, i) => [rank(k), i, k]).sort((a, b) => a[0] - b[0] || a[1] - b[1]).map(x => x[2]);
    }
    function plain(t) { return t.normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase(); }
    function add(k) { Session.setLayouts([...Session.layouts, k]); adding = false; }
    function remove(i) { Session.setLayouts(Session.layouts.filter((k, n) => n !== i)); }
    function put(i, to) { const l = [...Session.layouts]; l.splice(to, 0, l.splice(i, 1)[0]); Session.setLayouts(l); }
    function open() { find.text = ""; adding = true; list.positionViewAtBeginning(); find.input.forceActiveFocus(); }
    spacing: 24

    ColumnLayout {
        visible: !page.adding; Layout.fillWidth: true; spacing: 4
        Label { visible: !page.simple; Layout.fillWidth: true; Layout.topMargin: -12; Layout.bottomMargin: 8; dim: true; wrapMode: Text.Wrap; text: Session.layouts.length > 1 ? qsTr("Clique em um para usar agora. Arraste para mudar a ordem: o primeiro é o que vale quando você entra.") : qsTr("Com dois ou mais teclados, a barra ganha um botão para trocar.") }
        // A linha segurada acompanha o mouse e as outras abrem espaço. A ordem só é gravada ao soltar.
        Item {
            id: rack
            readonly property int pitch: 54
            readonly property bool many: Session.layouts.length > 1
            property int held: -1
            property int over: -1
            property real at: 0
            Layout.fillWidth: true; implicitHeight: Session.layouts.length * pitch - 4
            function move(i, by) { const to = i + by; if (to >= 0 && to < Session.layouts.length) { page.put(i, to); Qt.callLater(focusRow, to); } }
            function focusRow(n) { rows.itemAt(n)?.forceActiveFocus(); } // a lista é refeita, e a linha perdia as setas depois do primeiro passo
            NumberAnimation { id: landing; target: rack; property: "at"; duration: Theme.ms(140); easing.type: Easing.OutCubic; onFinished: { const i = rack.held, to = rack.over; rack.held = -1; if (i !== to) page.put(i, to); } }
            Repeater {
                id: rows
                model: Session.layouts
                Rectangle {
                    id: row
                    required property var modelData
                    required property int index
                    readonly property bool up: rack.held === index
                    readonly property bool on: Session.layout === index
                    readonly property int spot: rack.held < 0 ? index : index > rack.held && index <= rack.over ? index - 1 : index < rack.held && index >= rack.over ? index + 1 : index
                    width: rack.width; height: 50; y: up ? rack.at : spot * rack.pitch; z: up ? 1 : 0; radius: 14
                    color: up ? Theme.window : m.containsMouse ? Theme.hover : Theme.sunk; border { width: up || activeFocus ? 2 : 0; color: Theme.accent }
                    scale: up && !landing.running ? 1.02 : 1
                    Behavior on y { enabled: rack.held >= 0 && !row.up; NumberAnimation { duration: Theme.ms(180); easing.type: Easing.OutCubic } }
                    Behavior on scale { NumberAnimation { duration: Theme.ms(120) } }
                    activeFocusOnTab: true
                    Keys.onUpPressed: rack.move(index, -1); Keys.onDownPressed: rack.move(index, 1); Keys.onSpacePressed: Session.setLayout(index)
                    Accessible.role: Accessible.Button; Accessible.name: modelData.name; Accessible.description: qsTr("Arraste, ou use as setas, para mudar a ordem")
                    MouseArea {
                        id: m
                        property real from: 0
                        property bool moved: false
                        anchors.fill: parent; hoverEnabled: true; preventStealing: true; cursorShape: row.up ? Qt.ClosedHandCursor : grip.visible && mouseX < 44 ? Qt.OpenHandCursor : Qt.PointingHandCursor
                        onPressed: e => { from = e.y; moved = false; }
                        onPositionChanged: e => {
                            if (!pressed || !rack.many || landing.running) return;
                            const y = mapToItem(rack, e.x, e.y).y;
                            if (!moved && Math.abs(y - row.index * rack.pitch - from) < 5) return;
                            moved = true; rack.at = Math.max(-8, Math.min(rack.height - row.height + 8, y - from)); rack.over = Math.max(0, Math.min(Session.layouts.length - 1, Math.round(rack.at / rack.pitch))); rack.held = row.index;
                        }
                        onReleased: { if (moved) { landing.to = rack.over * rack.pitch; landing.restart(); } else Session.setLayout(row.index); }
                        onCanceled: if (moved) { rack.over = row.index; landing.to = row.index * rack.pitch; landing.restart(); }
                    }
                    RowLayout {
                        anchors { fill: parent; leftMargin: 14; rightMargin: 8 } spacing: 12
                        Icon { id: grip; visible: rack.many; name: "grip"; size: 20; stroke: 2.6; color: Theme.dim }
                        Icon { visible: !rack.many; name: "keyb"; size: 20 }
                        Label { Layout.fillWidth: true; text: row.modelData.name; font.weight: Font.Medium }
                        Icon { visible: row.on && rack.many; name: "check"; size: 18; stroke: 2.2 }
                        Label { dim: true; text: row.modelData.tag; font.weight: Font.DemiBold }
                        RoundButton { visible: rack.many; flat: true; icon: "x"; hint: qsTr("Tirar %1").arg(row.modelData.name); onClicked: page.remove(row.index) }
                        Item { visible: !rack.many; implicitWidth: 2 }
                    }
                }
            }
        }
        RowLayout {
            Layout.topMargin: 10; spacing: 14
            TextButton { visible: Session.layouts.length < Session.maxLayouts; primary: !page.simple; text: qsTr("Adicionar teclado"); onClicked: page.open() }
            Label { visible: Session.layouts.length >= Session.maxLayouts; dim: true; text: qsTr("O sistema aceita até quatro teclados. Tire um para adicionar outro.") }
        }
    }
    ColumnLayout {
        visible: !page.adding; Layout.fillWidth: true; spacing: 8
        Label { text: qsTr("Testar"); bold: true }
        Field { icon: "pen"; placeholder: qsTr("Escreva aqui para ver os acentos") }
    }
    RowLayout {
        visible: !page.simple && !page.adding && Session.layouts.length > 1; Layout.fillWidth: true; spacing: 16
        ColumnLayout { spacing: 1; Label { Layout.fillWidth: true; text: qsTr("Atalho para trocar de teclado"); font.weight: Font.Medium } Label { Layout.fillWidth: true; dim: true; text: qsTr("Fica na página Atalhos, no grupo Sistema") } }
        TextButton { text: qsTr("Ver atalhos"); onClicked: Ui.settings = "keys" }
    }

    ColumnLayout {
        visible: page.adding; Layout.fillWidth: true; spacing: 10
        RowLayout {
            spacing: 10
            Field { id: find; icon: "search"; placeholder: qsTr("Idioma, país ou modelo, como ABNT2"); onAccepted: if (page.hits.length) page.add(page.hits[0]); input.Keys.onEscapePressed: page.adding = false; onTextChanged: list.positionViewAtBeginning() }
            TextButton { text: qsTr("Cancelar"); onClicked: page.adding = false }
        }
        ListView {
            id: list
            visible: page.hits.length > 0; Layout.fillWidth: true; implicitHeight: page.simple ? 330 : 440; clip: true; boundsBehavior: Flickable.StopAtBounds
            model: page.hits
            delegate: MenuRow { required property var modelData; width: list.width; icon: "keyb"; text: modelData.name; detail: modelData.code.toUpperCase(); mark: "plus"; onClicked: page.add(modelData) }
        }
        Label { visible: !page.hits.length; dim: true; text: qsTr("Nenhum teclado com esse nome") }
    }
}
