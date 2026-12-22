import QtQuick
import QtQuick.Window

// Botão que abre uma lista para escolher uma opção. options: [[valor, nome], ...]
Rectangle {
    id: p
    property var options: []
    property var value
    property string hint
    property string empty: qsTr("Escolher")
    signal picked(var v)
    readonly property var now: options.find(o => o[0] === value)
    property bool open: false
    implicitWidth: Math.max(150, t.implicitWidth + 58); implicitHeight: 38; radius: 12
    color: m.containsMouse || open ? Theme.hover : Theme.sunk
    Accessible.role: Accessible.ComboBox; Accessible.name: hint
    Label { id: t; x: 14; anchors.verticalCenter: parent.verticalCenter; width: parent.width - 44; text: p.now?.[1] ?? p.empty; font.weight: Font.Medium }
    Icon { anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter } name: "fwd"; size: 14; rotation: 90 }
    MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: p.open = p.options.length > 0 }
    Loader {
        active: p.open
        sourceComponent: MouseArea {
            id: cover
            parent: p.Window.contentItem; anchors.fill: parent; z: 100; acceptedButtons: Qt.AllButtons
            onPressed: p.open = false
            onWheel: e => e.accepted = true
            readonly property point at: p.mapToItem(parent, 0, p.height + 6)
            Glass {
                id: box
                x: Math.min(cover.width - width - 10, cover.at.x); width: Math.max(p.width, 190); height: Math.min(8 * 36, list.contentHeight) + 12; radius: 14; color: Theme.window
                y: cover.at.y + height > cover.height - 10 ? Math.max(10, cover.at.y - p.height - 12 - height) : cover.at.y
                focus: true; Component.onCompleted: forceActiveFocus(); Keys.onEscapePressed: p.open = false
                ListView {
                    id: list
                    anchors { fill: parent; margins: 6 } clip: true; boundsBehavior: Flickable.StopAtBounds; model: p.options
                    Component.onCompleted: positionViewAtIndex(p.options.indexOf(p.now), ListView.Center)
                    delegate: Rectangle {
                        required property var modelData
                        width: list.width; height: 36; radius: 9; color: o.containsMouse ? Theme.hover : "transparent"
                        Label { x: 11; anchors.verticalCenter: parent.verticalCenter; width: parent.width - 44; text: parent.modelData[1]; bold: parent.modelData[0] === p.value }
                        Icon { visible: parent.modelData[0] === p.value; anchors { right: parent.right; rightMargin: 11; verticalCenter: parent.verticalCenter } name: "check"; size: 17; stroke: 2.2 }
                        MouseArea { id: o; anchors.fill: parent; hoverEnabled: true; onClicked: { p.open = false; if (parent.modelData[0] !== p.value) p.picked(parent.modelData[0]); } }
                    }
                }
            }
        }
    }
}
