import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets

PanelWindow {
    id: launcher
    signal dismissed()
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "mini-shell-launcher"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    color: "#f5101014"

    readonly property var results: {
        const q = search.text.trim().toLowerCase();
        return DesktopEntries.applications.values
            .filter(a => !a.noDisplay && (q === "" || a.name.toLowerCase().includes(q)))
            .sort((a, b) => a.name.localeCompare(b.name));
    }
    function launch(app) { if (app) { app.execute(); launcher.dismissed(); } }

    MouseArea { anchors.fill: parent; onClicked: launcher.dismissed() }

    Rectangle {
        id: box
        anchors { top: parent.top; topMargin: 90; horizontalCenter: parent.horizontalCenter }
        width: 420; height: 44; radius: 22
        color: Theme.hover
        TextInput {
            id: search
            anchors { fill: parent; leftMargin: 20; rightMargin: 20 }
            verticalAlignment: TextInput.AlignVCenter
            color: Theme.text
            font { family: Theme.font; pixelSize: 16 }
            focus: true
            onTextChanged: grid.currentIndex = 0
            Keys.onEscapePressed: launcher.dismissed()
            Keys.onReturnPressed: launcher.launch(launcher.results[grid.currentIndex])
            Keys.onDownPressed: grid.moveCurrentIndexDown()
            Keys.onUpPressed: grid.moveCurrentIndexUp()
            Keys.onTabPressed: grid.moveCurrentIndexRight()
            Text { visible: !search.text; text: "Buscar aplicativos"; color: Theme.dim; font: search.font; anchors.verticalCenter: parent.verticalCenter }
        }
    }

    GridView {
        id: grid
        anchors { top: box.bottom; topMargin: 40; bottom: parent.bottom; bottomMargin: 40; horizontalCenter: parent.horizontalCenter }
        width: Math.min(6, Math.floor((parent.width - 80) / cellWidth)) * cellWidth
        cellWidth: 150; cellHeight: 140
        clip: true
        model: launcher.results
        delegate: Rectangle {
            id: cell
            required property var modelData
            required property int index
            width: grid.cellWidth - 10; height: grid.cellHeight - 10
            radius: 16
            color: GridView.isCurrentItem || area.containsMouse ? Theme.hover : "transparent"
            Column {
                anchors.centerIn: parent
                spacing: 10
                IconImage { implicitSize: 64; source: Quickshell.iconPath(cell.modelData.icon, "application-x-executable"); anchors.horizontalCenter: parent.horizontalCenter }
                Text { text: cell.modelData.name; color: Theme.text; width: cell.width - 12; elide: Text.ElideRight; horizontalAlignment: Text.AlignHCenter; font { family: Theme.font; pixelSize: 13 } }
            }
            MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; onClicked: launcher.launch(cell.modelData) }
        }
    }
}
