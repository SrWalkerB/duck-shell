import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Duck

// Cópias que demoram: quanto falta e um botão para parar. Aparece sozinho, no canto de baixo.
PanelWindow {
    id: win
    WlrLayershell.namespace: "notification"
    WlrLayershell.layer: WlrLayer.Top
    anchors { bottom: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    implicitWidth: 400; implicitHeight: col.height + 60 + col.lift
    color: "transparent"
    mask: Region { item: col }
    Column {
        id: col
        readonly property int lift: Store.data.dockHide === "never" ? Theme.iconSize + 60 : 20
        x: 30; y: 30; width: 350; spacing: 10
        Repeater {
            model: ScriptModel { values: Files.jobs.slice(0, 4); objectProp: "id" }
            Glass {
                id: card
                required property var modelData
                readonly property real part: modelData.total > 0 ? Math.min(1, modelData.done / modelData.total) : 0
                width: 350; height: 78; radius: 18; color: Theme.panel
                Label { x: 16; y: 12; width: parent.width - 66; bold: true; text: Desktop.jobTitle(card.modelData) }
                Label { x: 16; y: 32; width: parent.width - 66; dim: true; text: Desktop.jobNote(card.modelData) }
                RoundButton { anchors { right: parent.right; rightMargin: 12; top: parent.top; topMargin: 12 } implicitWidth: 28; implicitHeight: 28; icon: "x"; flat: true; hint: qsTr("Parar a cópia"); onClicked: Files.stop(card.modelData.id) }
                Rectangle {
                    x: 16; y: 58; width: parent.width - 32; height: 6; radius: 3; color: Theme.rail
                    Accessible.role: Accessible.ProgressBar; Accessible.name: Desktop.jobTitle(card.modelData)
                    Rectangle { width: Math.max(6, parent.width * card.part); height: 6; radius: 3; color: Theme.accent; Behavior on width { NumberAnimation { duration: Theme.ms(240) } } }
                }
                NumberAnimation on opacity { from: 0; to: 1; duration: Theme.ms(160) }
            }
        }
    }
}
