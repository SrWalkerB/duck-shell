import QtQuick

Rectangle {
    id: t
    property bool on: false
    property string hint
    signal clicked()
    implicitWidth: 46; implicitHeight: 26; radius: 13
    color: on ? Theme.accent : Qt.alpha(Theme.dim, .6)
    Behavior on color { ColorAnimation { duration: Theme.ms(160) } }
    Accessible.role: Accessible.CheckBox; Accessible.name: hint
    Rectangle { x: t.on ? 23 : 3; y: 3; width: 20; height: 20; radius: 10; color: "#fff"; Behavior on x { NumberAnimation { duration: Theme.ms(160); easing.type: Easing.OutCubic } } }
    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: t.clicked() }
}
