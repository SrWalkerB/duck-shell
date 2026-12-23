import QtQuick

Rectangle {
    id: b
    property string text
    property bool primary: false
    signal clicked()
    implicitWidth: t.implicitWidth + 26; implicitHeight: 34; radius: 12
    color: primary ? Qt.darker(Theme.accent, m.containsMouse ? 1.14 : 1) : m.containsMouse ? Theme.hover : Theme.sunk
    scale: m.pressed ? .97 : 1
    Behavior on color { ColorAnimation { duration: Theme.ms(120) } }
    Accessible.role: Accessible.Button; Accessible.name: text
    Text { id: t; anchors.centerIn: parent; width: Math.min(implicitWidth, b.width - 16); elide: Text.ElideRight; text: b.text; textFormat: Text.PlainText; color: b.primary ? "#fff" : Theme.ink; font { family: Theme.font; pixelSize: 13; weight: Font.DemiBold } }
    MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: b.clicked() }
}
