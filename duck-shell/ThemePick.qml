import QtQuick
import QtQuick.Layouts

// Tema claro ou escuro, com uma amostra de cada.
Section {
    title: qsTr("Tema")
    RowLayout {
        spacing: 14
        Repeater {
            model: [[false, qsTr("Claro"), "#fffdfb", "#33191c"], [true, qsTr("Escuro"), "#2a1a22", "#f8ecec"]]
            ColumnLayout {
                id: pic
                required property var modelData
                readonly property bool on: Store.data.dark === modelData[0]
                spacing: 7
                Accessible.role: Accessible.RadioButton; Accessible.name: modelData[1]; Accessible.checked: on
                Rectangle {
                    implicitWidth: 168; implicitHeight: 100; radius: 13; color: Theme.line; border { width: 3; color: pic.on ? Theme.accent : Theme.line }
                    Image { anchors { fill: parent; margins: 3 } source: Theme.wallpaper; sourceSize.width: 340; fillMode: Image.PreserveAspectCrop; asynchronous: true }
                    Rectangle {
                        x: 20; y: 22; width: 128; height: 75; topLeftRadius: 8; topRightRadius: 8; color: pic.modelData[2]
                        Rectangle { x: 10; y: 12; width: 70; height: 6; radius: 3; color: pic.modelData[3] }
                        Rectangle { x: 10; y: 26; width: 42; height: 6; radius: 3; color: Theme.accent }
                    }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Store.data.dark = pic.modelData[0] }
                }
                Label { Layout.alignment: Qt.AlignHCenter; text: pic.modelData[1]; bold: pic.on }
            }
        }
    }
}
