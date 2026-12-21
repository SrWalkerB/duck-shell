import QtQuick
import QtQuick.Layouts

// Botão grande dos controles rápidos: o corpo liga e desliga, a seta abre a lista.
Rectangle {
    id: t
    property string icon
    property string title
    property string detail
    property bool on: false
    property bool more: false
    readonly property color fg: on ? "#fff" : Theme.ink
    signal clicked()
    signal opened()
    Layout.fillWidth: true; Layout.preferredWidth: 1
    implicitHeight: 58; radius: 12
    color: on ? Theme.accent : a.containsMouse ? Theme.hover : Theme.sunk
    Behavior on color { ColorAnimation { duration: Theme.ms(160) } }
    Accessible.role: Accessible.Button; Accessible.name: title
    MouseArea { id: a; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: t.clicked() }
    RowLayout {
        anchors { fill: parent; leftMargin: 14; rightMargin: t.more ? 0 : 10 }
        spacing: 11
        Icon { name: t.icon; size: 20; color: t.fg }
        ColumnLayout { spacing: 0; Label { Layout.fillWidth: true; text: t.title; bold: true; color: t.fg } Label { Layout.fillWidth: true; text: t.detail; font.pixelSize: 12; color: t.fg; opacity: .85 } }
        Rectangle {
            visible: t.more
            Layout.fillHeight: true; Layout.preferredWidth: 32; topRightRadius: 12; bottomRightRadius: 12
            color: b.containsMouse ? "#24000000" : "transparent"
            Icon { anchors.centerIn: parent; name: "fwd"; size: 16; color: t.fg }
            MouseArea { id: b; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: t.opened() }
        }
    }
}
