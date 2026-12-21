import QtQuick
import QtQuick.Effects

// Fundo de vidro com borda e sombra.
Item {
    id: glass
    property real radius: 24
    property color color: Theme.glass
    default property alias content: inner.data
    RectangularShadow { anchors.fill: parent; radius: glass.radius; offset.y: 6; blur: 22; color: Theme.shadow }
    Rectangle { id: inner; anchors.fill: parent; radius: glass.radius; color: glass.color; border { width: 1; color: Theme.edge } }
}
