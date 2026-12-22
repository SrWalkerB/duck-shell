import QtQuick

// Cor de destaque.
Section {
    title: qsTr("Cor de destaque")
    Row {
        spacing: 12
        Repeater {
            model: [[qsTr("Carmim"), "#a3213f"], [qsTr("Laranja"), "#b4500c"], [qsTr("Ameixa"), "#7b3a86"], [qsTr("Azul"), "#0b679f"], [qsTr("Verde"), "#2c6e49"], [qsTr("Grafite"), "#4b4f58"]]
            Rectangle {
                required property var modelData
                readonly property bool on: Store.data.accent === modelData[1]
                width: 38; height: 38; radius: 19; color: modelData[1]; scale: sw.containsMouse ? 1.08 : 1
                Behavior on scale { NumberAnimation { duration: Theme.ms(120) } }
                Accessible.role: Accessible.RadioButton; Accessible.name: modelData[0]; Accessible.checked: on
                Icon { visible: parent.on; anchors.centerIn: parent; name: "check"; color: "#fff"; size: 20; stroke: 2.4 }
                MouseArea { id: sw; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Store.data.accent = parent.modelData[1] }
            }
        }
    }
}
