import QtQuick

// Botão das pílulas de cima.
Rectangle {
    id: pill
    property bool current: false
    property string text
    property string hint: text
    default property alias content: slot.data
    signal clicked()
    signal menuAsked()
    signal scrolled(int step)
    implicitWidth: Math.max(32, (text ? label.implicitWidth : slot.childrenRect.width) + 18); implicitHeight: 26
    radius: 13
    color: current ? Theme.accent : mouse.containsMouse ? Theme.hover : "transparent"
    Behavior on color { ColorAnimation { duration: Theme.ms(120) } }
    Accessible.role: Accessible.Button; Accessible.name: hint
    Text { id: label; anchors.centerIn: parent; visible: pill.text; text: pill.text; textFormat: Text.PlainText; color: pill.current ? "#fff" : Theme.ink; font { family: Theme.font; pixelSize: 14; weight: Font.DemiBold; features: ({ "tnum": 1 }) } }
    Item { id: slot; anchors.centerIn: parent; width: childrenRect.width; height: childrenRect.height }
    MouseArea { id: mouse; anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.RightButton; onClicked: e => e.button === Qt.RightButton ? pill.menuAsked() : pill.clicked(); onWheel: e => { const y = e.angleDelta.y; turned = turned * y < 0 ? y : turned + y; if (Math.abs(turned) >= 120) { pill.scrolled(turned > 0 ? 1 : -1); turned = 0; } } property real turned: 0 } // o touchpad manda muitos passos pequenos; vale um a cada volta de roda
}
