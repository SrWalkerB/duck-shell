import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Services.Pipewire

PanelWindow {
    id: bar
    signal appsClicked()
    anchors { top: true; left: true; right: true }
    implicitHeight: Theme.barHeight
    color: Theme.bar

    SystemClock { id: clock; precision: SystemClock.Minutes }
    PwObjectTracker { objects: [Pipewire.defaultAudioSink] }

    component Label: Text {
        color: Theme.text
        font { family: Theme.font; pixelSize: 14; weight: Font.DemiBold }
    }
    component Pill: Rectangle {
        property alias hovered: area.containsMouse
        signal clicked()
        default property alias content: slot.data
        implicitWidth: slot.childrenRect.width + 20
        implicitHeight: 26
        radius: 13
        color: hovered ? Theme.hover : "transparent"
        Item { id: slot; x: 10; width: childrenRect.width; height: parent.height }
        MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; onClicked: parent.clicked() }
    }

    RowLayout {
        anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter }
        spacing: 6
        Workspaces { screen: bar.screen }
        Pill {
            onClicked: bar.appsClicked()
            Label { text: "Apps"; anchors.verticalCenter: parent.verticalCenter }
        }
    }

    Label {
        anchors.centerIn: parent
        text: Qt.formatDateTime(clock.date, "MMM d  h:mm AP")
    }

    RowLayout {
        anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
        spacing: 14
        Repeater {
            model: SystemTray.items
            Image {
                id: tray
                required property var modelData
                source: modelData.icon
                sourceSize { width: 16; height: 16 }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: mouse => {
                        if (mouse.button === Qt.LeftButton && !tray.modelData.onlyMenu) { tray.modelData.activate(); return; }
                        const p = tray.mapToItem(null, 0, bar.height);
                        tray.modelData.display(bar, p.x, p.y);
                    }
                }
            }
        }
        Label {
            readonly property var audio: Pipewire.defaultAudioSink?.audio ?? null
            visible: audio !== null
            text: audio ? (audio.muted ? "Mudo" : "Vol " + Math.round(audio.volume * 100) + "%") : ""
            MouseArea {
                anchors.fill: parent
                onClicked: parent.audio.muted = !parent.audio.muted
                onWheel: w => parent.audio.volume = Math.max(0, Math.min(1, parent.audio.volume + (w.angleDelta.y > 0 ? 0.05 : -0.05)))
            }
        }
    }
}
