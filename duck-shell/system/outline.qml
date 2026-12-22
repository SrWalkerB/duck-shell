import QtQuick
import QtQuick.Window as QuickWindow

// Onde a janela vai ficar ao soltar. No lugar da prévia do KDE, que cobria tudo de branco.
QuickWindow.Window {
    id: window
    readonly property rect all: outline.unifiedGeometry
    property bool animate: false
    function put(g) { box.x = g.x - all.x; box.y = g.y - all.y; box.width = g.width; box.height = g.height; }
    flags: Qt.BypassWindowManagerHint | Qt.FramelessWindowHint
    color: "transparent"
    x: all.x; y: all.y; width: all.width; height: all.height
    visible: outline.active
    onVisibleChanged: if (visible) {
        const from = outline.visualParentGeometry;
        animate = false; put(from.width > 0 && from.height > 0 ? from : outline.geometry); animate = true; put(outline.geometry);
    }
    Connections { target: outline; function onUnifiedGeometryChanged() { if (window.visible) { window.animate = false; window.put(outline.geometry); window.animate = true; } } }
    component Move: NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
    Item {
        id: box
        Behavior on x { enabled: window.animate; Move {} }
        Behavior on y { enabled: window.animate; Move {} }
        Behavior on width { enabled: window.animate; Move {} }
        Behavior on height { enabled: window.animate; Move {} }
        Rectangle { anchors { fill: parent; margins: 8 } radius: 16; color: "#38ffffff"; border { width: 1; color: "#40000000" } }
        Rectangle { anchors { fill: parent; margins: 9 } radius: 15; color: "transparent"; border { width: 2; color: "#d9ffffff" } }
    }
}
