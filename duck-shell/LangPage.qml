import QtQuick
import QtQuick.Layouts
import Duck

// Idioma: o shell muda na hora; os outros apps, na próxima entrada. Cada um aparece escrito nele mesmo, para a pessoa achar o seu.
ColumnLayout {
    id: page
    property int room: 380 // altura da lista
    readonly property var all: Lang.list()
    readonly property var hits: { const q = plain(find.text).split(/\s+/).filter(w => w); return all.filter(l => { const t = plain(`${l.name} ${l.place} ${l.words}`); return q.every(w => t.includes(w)); }); }
    function plain(t) { return t.normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase(); }
    spacing: 14
    Field { id: find; icon: "search"; placeholder: qsTr("Buscar idioma ou país"); onAccepted: { if (page.hits.length) Store.data.language = page.hits[0].id; list.forceActiveFocus(); } onTextChanged: list.positionViewAtBeginning() }
    ListView {
        id: list
        visible: page.hits.length > 0; Layout.fillWidth: true; implicitHeight: Math.min(contentHeight, Math.floor((page.room - (extra.visible ? extra.implicitHeight + 14 : 0) - 26) / 49) * 49 + 26); keyNavigationEnabled: false // sempre meia linha à mostra: há mais embaixo
        clip: true; boundsBehavior: Flickable.StopAtBounds; spacing: 3
        model: page.hits
        Component.onCompleted: positionViewAtIndex(page.hits.findIndex(l => l.id === Lang.chosen), ListView.Contain)
        delegate: Rectangle {
            id: row
            required property var modelData
            readonly property bool on: Lang.chosen === modelData.id
            width: list.width; height: 46; radius: 12; color: on ? Theme.accent : m.containsMouse ? Theme.hover : "transparent"
            Behavior on color { ColorAnimation { duration: Theme.ms(140) } }
            Accessible.role: Accessible.RadioButton; Accessible.name: modelData.name + ", " + modelData.place; Accessible.checked: on
            RowLayout {
                anchors { fill: parent; leftMargin: 16; rightMargin: 16 } spacing: 12
                Label { text: row.modelData.name; color: row.on ? "#fff" : Theme.ink; font { pixelSize: 15; weight: Font.DemiBold } }
                Label { Layout.fillWidth: true; text: row.modelData.place; color: row.on ? "#e0ffffff" : Theme.dim }
                Icon { visible: row.on; name: "check"; size: 18; stroke: 2.4; color: "#fff" }
            }
            MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Store.data.language = row.modelData.id }
        }
    }
    Label { visible: !page.hits.length; dim: true; text: qsTr("Nenhum idioma com esse nome") }
    ColumnLayout {
        id: extra
        readonly property bool ours: Lang.chosen.startsWith(Lang.now)
        readonly property bool need: !Lang.apps && Starter.manager !== ""
        readonly property bool after: Lang.apps && Lang.session !== Lang.chosen
        visible: !ours || need || after; Layout.fillWidth: true; spacing: 12
        Rule {}
        Label { visible: !extra.ours; Layout.fillWidth: true; dim: true; wrapMode: Text.Wrap; text: qsTr("O Duck Shell ainda não fala este idioma e aparece em inglês. Os outros apps podem usá-lo.") }
        // Os outros programas usam o idioma do sistema, que pode não ter este.
        RowLayout {
            visible: extra.need; Layout.fillWidth: true; spacing: 16
            ColumnLayout {
                spacing: 1
                Label { Layout.fillWidth: true; text: qsTr("Usar também nos outros apps"); font.weight: Font.Medium }
                Label { Layout.fillWidth: true; wrapMode: Text.Wrap; dim: !Starter.learnError; color: Starter.learnError ? (Theme.dark ? "#ff8fa0" : Theme.danger) : Theme.dim; text: Starter.learnError || qsTr("O sistema vai pedir a sua senha para instalar este idioma.") }
            }
            TextButton { text: Starter.learning ? qsTr("Instalando…") : qsTr("Instalar"); onClicked: Starter.learn() }
        }
        Label { visible: extra.after; Layout.fillWidth: true; dim: true; wrapMode: Text.Wrap; text: qsTr("Os outros apps mudam quando você sair e entrar de novo.") }
    }
}
