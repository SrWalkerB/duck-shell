import QtQuick
import Quickshell
import Quickshell.Widgets
import Duck
import org.kde.pipewire as PipeWire

// Miniaturas ao vivo das janelas de um app. Só existem enquanto estão na tela.
Glass {
    id: pv
    property var windows: []
    signal picked(var win)
    signal menuAsked(var win, var item)
    readonly property bool hovered: hover.hovered
    readonly property int thumbW: Math.max(120, Math.min(210, (maxWidth - 60) / Math.max(1, windows.length) - 30))
    property real maxWidth: 1000
    radius: 20
    width: cards.width + 16; height: cards.height + 16
    HoverHandler { id: hover }
    Row {
        id: cards; x: 8; y: 8; spacing: 4
        Repeater {
            model: ScriptModel { values: pv.windows; objectProp: "uuid" }
            Rectangle {
                id: card
                required property var modelData
                width: pv.thumbW + 18; height: Math.round(pv.thumbW * .6) + 48
                radius: 13; color: mouse.containsMouse || x_.containsMouse ? Theme.hover : modelData.active ? Theme.line : "transparent"
                MouseArea { id: mouse; anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.RightButton; onClicked: e => e.button === Qt.RightButton ? pv.menuAsked(card.modelData, card) : pv.picked(card.modelData) }
                IconImage { x: 9; y: 11; implicitSize: 18; source: Apps.icon(card.modelData.appId) }
                Text { x: 35; y: 11; width: parent.width - 70; text: card.modelData.title; textFormat: Text.PlainText; elide: Text.ElideRight; color: Theme.ink; font { family: Theme.font; pixelSize: 13; weight: Font.DemiBold } }
                Rectangle {
                    anchors { right: parent.right; rightMargin: 6; top: parent.top; topMargin: 6 }
                    width: 28; height: 28; radius: 9; color: x_.containsMouse ? "#d3304a" : "transparent"
                    Icon { anchors.centerIn: parent; size: 16; path: "M6 6l12 12M18 6L6 18"; color: x_.containsMouse ? "#fff" : Theme.ink }
                    MouseArea { id: x_; anchors.fill: parent; hoverEnabled: true; onClicked: Windows.close(card.modelData) }
                }
                ClippingRectangle {
                    x: 9; y: 39; width: pv.thumbW; height: Math.round(pv.thumbW * .6); radius: 8; color: Theme.line
                    Stream { id: cast; window: !pv.visible || card.modelData.minimized ? "" : card.modelData.uuid } // some junto com a miniatura, para não guardar imagem à toa
                    PipeWire.PipeWireSourceItem { id: live; anchors.fill: parent; nodeId: cast.node; opacity: ready ? 1 : 0 } // invisível não recebe imagem
                    IconImage { visible: !live.ready; anchors.centerIn: parent; implicitSize: 48; source: Apps.icon(card.modelData.appId) }
                    Rectangle { visible: card.modelData.minimized; anchors { bottom: parent.bottom; bottomMargin: 8; horizontalCenter: parent.horizontalCenter } width: tag.width + 18; height: 19; radius: 9; color: "#241318"; Text { id: tag; anchors.centerIn: parent; text: qsTr("minimizada"); color: "#fff"; font { family: Theme.font; pixelSize: 11; weight: Font.DemiBold } } }
                }
            }
        }
    }
}
