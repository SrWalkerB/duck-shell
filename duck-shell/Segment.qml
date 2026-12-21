import QtQuick

// Escolha única em botões lado a lado. options: [[valor, nome], ...]
Rectangle {
    id: s
    property var options: []
    property var value
    signal picked(var v)
    implicitWidth: row.width + 6; implicitHeight: 40; radius: 12; color: Theme.sunk
    Row {
        id: row; x: 3; y: 3
        Repeater {
            model: s.options
            Rectangle {
                id: o
                required property var modelData
                readonly property bool on: s.value === modelData[0]
                width: t.implicitWidth + 28; height: 34; radius: 9; color: on ? Theme.accent : m.containsMouse ? Theme.hover : "transparent"
                Behavior on color { ColorAnimation { duration: Theme.ms(140) } }
                Accessible.role: Accessible.RadioButton; Accessible.name: modelData[1]; Accessible.checked: on
                Label { id: t; anchors.centerIn: parent; text: o.modelData[1]; font.pixelSize: 13; bold: o.on; color: o.on ? "#fff" : Theme.ink }
                MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: s.picked(o.modelData[0]) }
            }
        }
    }
}
