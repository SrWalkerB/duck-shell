import QtQuick
import QtQuick.Layouts

// Linha clicável com ícone, texto e um detalhe embaixo.
Rectangle {
    id: r
    property string icon
    property string text
    property string detail
    property string mark
    property bool picked: false
    signal clicked()
    Layout.fillWidth: true
    implicitWidth: 200; implicitHeight: detail ? 50 : 38; radius: 10
    color: picked || m.containsMouse ? Theme.hover : "transparent"
    Behavior on color { ColorAnimation { duration: Theme.ms(100) } }
    Accessible.role: Accessible.Button; Accessible.name: text
    RowLayout {
        anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
        spacing: 11
        Icon { visible: r.icon; name: r.icon; size: 20 }
        ColumnLayout { spacing: 1; Label { Layout.fillWidth: true; text: r.text; bold: r.detail !== "" || r.picked } Label { Layout.fillWidth: true; visible: r.detail; text: r.detail; dim: true } }
        Icon { visible: r.mark; name: r.mark; stroke: r.mark === "check" ? 2.2 : 1.7; size: r.mark === "check" ? 18 : 16 }
    }
    MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: r.clicked() }
}
