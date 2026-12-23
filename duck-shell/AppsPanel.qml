import QtQuick
import QtQuick.Layouts
import Quickshell

// Todos os apps instalados, com busca.
ColumnLayout {
    id: p
    readonly property int wide: 600
    spacing: 14
    readonly property string query: field.text.trim().toLowerCase()
    function plain(s) { return (s ?? "").normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase(); }
    readonly property var found: { const q = plain(query); return !q ? Apps.visible : Apps.visible.filter(e => plain(Apps.name(e)).includes(q) || plain(e.genericName).includes(q) || (e.keywords ?? []).some(k => plain(k).startsWith(q))).sort((a, b) => plain(b.name).startsWith(q) - plain(a.name).startsWith(q)); }
    function run(e) { Ui.close(); Apps.launch(e); }
    onFoundChanged: Qt.callLater(first) // depois de a lista mudar de lugar; antes, o marcado andava junto com o app
    function first() { grid.currentIndex = 0; }

    Field {
        id: field
        icon: "search"; placeholder: qsTr("Buscar apps")
        Component.onCompleted: input.forceActiveFocus()
        onAccepted: if (p.found.length) p.run(p.found[Math.max(0, grid.currentIndex)])
        Keys.onPressed: e => {
            const step = { [Qt.Key_Down]: 4, [Qt.Key_Up]: -4, [Qt.Key_Tab]: 1, [Qt.Key_Backtab]: -1 }[e.key];
            if (step) { grid.currentIndex = Math.max(0, Math.min(p.found.length - 1, grid.currentIndex + step)); e.accepted = true; }
        }
    }
    GridView {
        id: grid
        Layout.fillWidth: true; Layout.preferredHeight: 432
        clip: true; cellWidth: width / 4; cellHeight: 108; boundsBehavior: Flickable.StopAtBounds
        model: ScriptModel { values: p.found; objectProp: "id" }
        delegate: Item {
            id: cell
            required property var modelData
            required property int index
            width: grid.cellWidth; height: grid.cellHeight
            Rectangle {
                anchors { fill: parent; margins: 3 }
                radius: 14
                color: m.containsMouse || (p.query && cell.index === grid.currentIndex) || (grid.currentIndex > 0 && cell.index === grid.currentIndex) ? Theme.hover : "transparent"
                Accessible.role: Accessible.Button; Accessible.name: Apps.name(cell.modelData)
                Image { anchors.horizontalCenter: parent.horizontalCenter; y: 12; width: 52; height: 52; sourceSize: Qt.size(104, 104); asynchronous: true; source: Quickshell.iconPath(cell.modelData.icon, "application-x-executable"); scale: m.pressed ? .92 : m.containsMouse ? 1.06 : 1; Behavior on scale { NumberAnimation { duration: Theme.ms(140); easing.type: Easing.OutCubic } } }
                Label { y: 74; width: parent.width - 12; x: 6; horizontalAlignment: Text.AlignHCenter; text: Apps.name(cell.modelData); font.pixelSize: 13 }
                MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: p.run(cell.modelData) }
            }
        }
        Label { anchors.centerIn: parent; visible: !p.found.length; dim: true; text: qsTr("Nenhum app com \"%1\".").arg(field.text) }
    }
    Rule {}
    UserRow {}
}
