import QtQuick
import Quickshell
import Quickshell.WindowManager

// ext-workspace: funciona em qualquer compositor que exponha o protocolo.
Row {
    id: root
    required property var screen
    readonly property var sets: WindowManager.screenProjection(screen)?.windowsets.filter(w => w.shouldDisplay) ?? []
    visible: sets.length > 0
    spacing: 8
    leftPadding: 8
    Repeater {
        model: ScriptModel { values: root.sets }
        Rectangle {
            id: dot
            required property var modelData
            anchors.verticalCenter: parent.verticalCenter
            width: modelData.active ? 26 : 7; height: modelData.active ? 9 : 7
            radius: height / 2
            color: modelData.active ? Theme.text : Theme.dim
            Behavior on width { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
            MouseArea { anchors.fill: parent; anchors.margins: -5; onClicked: dot.modelData.activate() }
        }
    }
}
