import QtQuick
import QtQuick.Layouts

// Controle deslizante. O ícone da esquerda também é botão (silenciar).
RowLayout {
    id: s
    property real value: 0
    property string icon
    property string source
    property string hint
    property bool dimmed: false
    property bool rolls: false // muda com a rolagem do mouse; não use dentro de uma página que rola
    property string shown: Math.round(track.shown * 100) + "%"
    signal moved(real v)
    signal iconClicked()
    Layout.fillWidth: true
    spacing: 10
    Icon { visible: s.icon; name: s.icon; size: 20; opacity: s.dimmed ? .5 : 1; MouseArea { anchors { fill: parent; margins: -6 } cursorShape: Qt.PointingHandCursor; onClicked: s.iconClicked() } }
    Image { visible: s.source; source: s.source; sourceSize: Qt.size(28, 28); Layout.preferredWidth: 28; Layout.preferredHeight: 28 }
    Item {
        id: track
        Layout.fillWidth: true; implicitWidth: 120; implicitHeight: 24
        opacity: s.dimmed ? .5 : 1
        readonly property real shown: Math.max(0, Math.min(1, s.value))
        Accessible.role: Accessible.Slider; Accessible.name: s.hint
        Rectangle { y: 9; width: parent.width; height: 6; radius: 3; color: Theme.rail }
        Rectangle { y: 9; width: thumb.x + 9; height: 6; radius: 3; color: Theme.accent }
        Rectangle { id: thumb; x: track.shown * (track.width - 18); y: 3; width: 18; height: 18; radius: 9; color: "#fff"; border { width: 1; color: "#33280a14" } scale: m.pressed ? 1.12 : 1; Behavior on scale { NumberAnimation { duration: Theme.ms(100) } } }
        MouseArea {
            id: m
            anchors { fill: parent; topMargin: -4; bottomMargin: -4 }
            cursorShape: Qt.PointingHandCursor
            function go(x) { s.moved(Math.max(0, Math.min(1, (x - 9) / (track.width - 18)))); }
            onPressed: e => go(e.x)
            onPositionChanged: e => go(e.x)
            onWheel: e => { e.accepted = s.rolls; if (s.rolls) s.moved(Math.max(0, Math.min(1, s.value + (e.angleDelta.y > 0 ? .05 : -.05)))); }
        }
    }
    Label { text: s.shown; dim: true; horizontalAlignment: Text.AlignRight; Layout.preferredWidth: Math.max(38, implicitWidth) }
}
