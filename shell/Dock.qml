import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets

PanelWindow {
    id: dock
    signal appsClicked()
    WlrLayershell.namespace: "mini-shell-dock"
    anchors.bottom: true
    margins.bottom: 8
    exclusiveZone: implicitHeight
    implicitWidth: row.width + 20
    implicitHeight: Theme.iconSize + 24
    color: "transparent"

    // Junta os apps fixados com as janelas abertas (wlr-foreign-toplevel), agrupadas por app.
    readonly property var apps: {
        const list = Theme.pinned.map(id => ({ id: id, windows: [] }));
        for (const w of ToplevelManager.toplevels.values) {
            const id = DesktopEntries.heuristicLookup(w.appId)?.id ?? w.appId;
            let app = list.find(a => a.id === id);
            if (!app) { app = { id: id, windows: [] }; list.push(app); }
            app.windows.push(w);
        }
        return list;
    }

    // O Hyprland não informa "minimizado", então sempre pedimos para restaurar antes de focar.
    function show(w) { w.minimized = false; w.activate(); }

    function trigger(app) {
        if (app.windows.length === 0) { DesktopEntries.heuristicLookup(app.id)?.execute(); return; }
        const i = app.windows.findIndex(w => w.activated);
        if (i < 0) show(app.windows[0]);
        else if (app.windows.length > 1) show(app.windows[(i + 1) % app.windows.length]);
        else app.windows[0].minimized = true;
    }

    component DockItem: Rectangle {
        id: item
        property string icon
        property int count: 0
        property bool active: false
        signal clicked(var mouse)
        width: Theme.iconSize + 8; height: width
        radius: 14
        color: area.containsMouse || active ? Theme.hover : "transparent"
        IconImage {
            visible: item.icon !== ""
            anchors.centerIn: parent
            implicitSize: Theme.iconSize - 4
            source: Quickshell.iconPath(item.icon, "application-x-executable")
            scale: area.pressed ? 0.9 : 1
            Behavior on scale { NumberAnimation { duration: 90 } }
        }
        Row {
            anchors { bottom: parent.bottom; bottomMargin: -5; horizontalCenter: parent.horizontalCenter }
            spacing: 3
            Repeater {
                model: Math.min(item.count, 3)
                Rectangle { width: item.active ? 10 : 5; height: 4; radius: 2; color: item.active ? Theme.accent : Theme.dim }
            }
        }
        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.MiddleButton
            onClicked: mouse => item.clicked(mouse)
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: Theme.radius
        color: Theme.surface
        border { width: 1; color: "#1fffffff" }
        Row {
            id: row
            anchors.centerIn: parent
            spacing: 6
            Repeater {
                model: ScriptModel { values: dock.apps; objectProp: "id" }
                DockItem {
                    required property var modelData
                    icon: DesktopEntries.heuristicLookup(modelData.id)?.icon ?? modelData.id
                    count: modelData.windows.length
                    active: modelData.windows.some(w => w.activated)
                    // Clique do meio abre uma nova janela.
                    onClicked: mouse => mouse.button === Qt.MiddleButton
                        ? DesktopEntries.heuristicLookup(modelData.id)?.execute()
                        : dock.trigger(modelData)
                }
            }
            Rectangle { width: 1; height: Theme.iconSize; color: "#33ffffff"; anchors.verticalCenter: parent.verticalCenter }
            DockItem {
                onClicked: dock.appsClicked()
                Grid {
                    anchors.centerIn: parent
                    columns: 3; spacing: 6
                    Repeater { model: 9; Rectangle { width: 7; height: 7; radius: 4; color: Theme.text } }
                }
            }
        }
    }
}
