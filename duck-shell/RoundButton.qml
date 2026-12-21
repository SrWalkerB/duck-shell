import QtQuick

// Botão redondo só com ícone.
Rectangle {
    id: b
    property string icon
    property string hint
    property bool flat: false
    signal clicked()
    implicitWidth: 34; implicitHeight: 34; radius: height / 2
    color: m.containsMouse || activeFocus ? Theme.hover : flat ? "transparent" : Theme.sunk
    scale: m.pressed ? .94 : 1
    Behavior on color { ColorAnimation { duration: Theme.ms(120) } }
    Behavior on scale { NumberAnimation { duration: Theme.ms(80) } }
    Accessible.role: Accessible.Button; Accessible.name: hint
    Icon { anchors.centerIn: parent; name: b.icon }
    MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: b.clicked() }
}
