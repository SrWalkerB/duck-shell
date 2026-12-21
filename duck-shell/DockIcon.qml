import QtQuick
import Quickshell
import Quickshell.Widgets

// Um item da dock: ícone, marcas de janela aberta e, se a pessoa quiser, o título da janela ao lado.
Item {
    id: item
    property string icon
    property string label
    property var windows: []
    property int size: Theme.iconSize
    property int nameWidth: 0       // 0: só o ícone
    property bool held: false       // sendo arrastado
    property bool target: false     // vai receber o que está sendo arrastado
    property bool movable: false
    property bool opening: false    // pedido, mas ainda sem janela
    readonly property bool hovered: mouse.containsMouse
    readonly property bool active: windows.some(w => w.active)
    signal clicked(var mouse)
    signal menuAsked()
    signal grabbed(real x)          // passou de 6 px com o botão apertado
    signal dragged(real x, real y)  // posição do mouse na tela da dock
    signal dropped()
    width: size + 6 + (nameWidth ? nameWidth + 16 : 0); height: size + 18
    Behavior on width { NumberAnimation { duration: Theme.ms(180); easing.type: Easing.OutCubic } }
    Accessible.role: Accessible.Button; Accessible.name: label

    Rectangle { visible: item.nameWidth > 0 || item.target; anchors { fill: parent; bottomMargin: item.target ? 6 : 8 } radius: 14; color: item.target ? Theme.accent : item.active || item.hovered ? Theme.hover : Theme.sunk }
    IconImage {
        id: art
        x: item.nameWidth ? 6 : 3; y: 5; implicitSize: item.size - (item.nameWidth ? 6 : 0)
        source: Quickshell.iconPath(item.icon, "application-x-executable")
        scale: item.held ? 1.08 : mouse.pressed ? .9 : item.hovered && !item.nameWidth ? 1.06 : 1
        transform: Translate { y: item.hovered && !mouse.pressed && !item.nameWidth && !item.held ? -6 : 0; Behavior on y { NumberAnimation { duration: Theme.ms(140); easing.type: Easing.OutCubic } } }
        SequentialAnimation on opacity {
            running: item.opening && Store.data.motion > 0; loops: Animation.Infinite; alwaysRunToEnd: true
            NumberAnimation { to: .45; duration: Theme.ms(380); easing.type: Easing.InOutSine }
            NumberAnimation { to: 1; duration: Theme.ms(380); easing.type: Easing.InOutSine }
        }
        Behavior on scale { NumberAnimation { duration: Theme.ms(140); easing.type: Easing.OutCubic } }
    }
    Label { visible: item.nameWidth > 0; x: item.size + 8; width: item.nameWidth; height: item.height - 8; verticalAlignment: Text.AlignVCenter; text: item.label; textFormat: Text.PlainText; bold: item.active; opacity: item.windows[0]?.minimized ? .6 : 1 }
    Row {
        anchors { bottom: parent.bottom; bottomMargin: 2; horizontalCenter: parent.horizontalCenter }
        spacing: 4
        Repeater {
            model: Math.min(item.windows.length, 5)
            Rectangle {
                required property int index
                readonly property bool on: index === 0 && item.active
                width: on ? 14 : 5; height: 5; radius: 3; color: on ? Theme.accentText : Theme.ink
                Behavior on width { NumberAnimation { duration: Theme.ms(180); easing.type: Easing.OutCubic } }
            }
        }
    }
    MouseArea {
        id: mouse
        property point from
        property bool moved: false
        anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton; preventStealing: true
        onPressed: e => { from = Qt.point(e.x, e.y); moved = false; if (e.button === Qt.RightButton) item.menuAsked(); }
        onPositionChanged: e => { 
            if (!(pressedButtons & Qt.LeftButton) || !item.movable) return;
            if (!moved && Math.hypot(e.x - from.x, e.y - from.y) >= 6) { moved = true; item.grabbed(from.x); }
            if (moved) { const p = mapToItem(null, e.x, e.y); item.dragged(p.x, e.y - from.y); }
        }
        onReleased: if (moved) item.dropped()
        onCanceled: if (moved) item.dropped()
        onClicked: e => { if (!moved && e.button !== Qt.RightButton) item.clicked(e); }
    }
}
