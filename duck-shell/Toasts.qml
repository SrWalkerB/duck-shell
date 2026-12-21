import QtQuick
import Quickshell
import Quickshell.Wayland

// Avisos novos no canto de cima. O mouse em cima segura o aviso na tela.
PanelWindow {
    id: win
    WlrLayershell.namespace: "notification"
    WlrLayershell.layer: WlrLayer.Overlay
    anchors { top: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    implicitWidth: 410; implicitHeight: Math.max(1, col.height + 90)
    color: "transparent"
    mask: Region { item: col }
    Column {
        id: col
        x: 30; y: 54; width: 360; spacing: 10
        move: Transition { NumberAnimation { property: "y"; duration: Theme.ms(160); easing.type: Easing.OutCubic } }
        Repeater {
            model: ScriptModel { values: Notices.toasts; objectProp: "id" }
            Glass {
                id: card
                required property var modelData
                width: 360; height: body.implicitHeight; radius: 18; color: Theme.panel
                Notice { id: body; anchors.fill: parent; note: card.modelData; toast: true; onGone: Notices.hide(card.modelData) }
                HoverHandler { id: over }
                Timer { interval: Notices.life(card.modelData); running: !over.hovered && card.modelData?.urgency !== 2; onTriggered: out.start() }
                transform: Translate { id: slide; x: 380 }
                NumberAnimation { target: slide; property: "x"; running: true; from: 380; to: 0; duration: Theme.ms(260); easing.type: Easing.OutCubic }
                SequentialAnimation { id: out; ParallelAnimation { NumberAnimation { target: slide; property: "x"; to: 60; duration: Theme.ms(160) } NumberAnimation { target: card; property: "opacity"; to: 0; duration: Theme.ms(160) } } ScriptAction { script: Notices.hide(card.modelData) } }
            }
        }
    }
}
