import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

// Menu do botão direito, igual em todo lugar. Setas e Enter funcionam; Esc ou clicar fora fecha.
PanelWindow {
    id: win
    readonly property var menu: Ui.menu ?? ({ items: [], x: 0, y: 0 })
    readonly property var items: (menu.items ?? []).filter(i => i !== undefined && i !== false)
    property int at: -1
    screen: menu.screen ?? Quickshell.screens[0]
    WlrLayershell.namespace: "duck-menu"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    function run(i) { const it = items[i]; if (!it || it.off) return; Ui.menu = null; it.run(); }
    function step(d) { let i = at < 0 && d < 0 ? items.length : at; for (let n = 0; n < items.length; n++) { i = (i + d + items.length) % items.length; if (items[i] && !items[i].off && !items[i].title) break; } at = i; }
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; onPressed: Ui.menu = null }
    FocusScope {
        anchors.fill: parent; focus: true
        Keys.onPressed: e => { if (e.key === Qt.Key_Escape) Ui.menu = null; else if (e.key === Qt.Key_Down) win.step(1); else if (e.key === Qt.Key_Up) win.step(-1); else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) win.run(win.at); }
        Glass {
            id: box
            property real shown: 0
            width: 268; height: list.implicitHeight + 16; radius: 16; color: Theme.panel
            x: Math.max(8, Math.min(parent.width - width - 8, win.menu.up ? win.menu.x - width / 2 : win.menu.x))
            y: win.menu.up ? win.menu.y - height : win.menu.y + height > parent.height - 8 ? Math.max(8, win.menu.y - height) : win.menu.y
            opacity: shown; scale: .94 + .06 * shown; transformOrigin: win.menu.up ? Item.Bottom : Item.TopLeft
            NumberAnimation on shown { running: true; to: 1; duration: Theme.ms(130); easing.type: Easing.OutCubic }
            MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }
            ColumnLayout {
                id: list; x: 8; y: 8; width: parent.width - 16; spacing: 0
                Repeater {
                    model: win.items.length
                    Item {
                        id: line
                        required property int index
                        readonly property var it: win.items[index]
                        Layout.fillWidth: true; implicitHeight: it === null ? 11 : it.title ? 28 : 36
                        Rectangle { visible: line.it === null; anchors.verticalCenter: parent.verticalCenter; x: 10; width: parent.width - 20; height: 1; color: Theme.line }
                        Rectangle {
                            anchors.fill: parent; visible: line.it !== null; radius: 10; opacity: line.it?.off ? .45 : 1
                            readonly property bool on: win.at === line.index && !line.it?.off && !line.it?.title
                            readonly property color ink: line.it?.bad ? (on ? "#fff" : Theme.dark ? "#ff8fa0" : Theme.danger) : line.it?.title ? Theme.dim : Theme.ink
                            color: on ? (line.it?.bad ? Theme.danger : Theme.hover) : "transparent"
                            Icon { id: ic; visible: !line.it?.title; x: 11; anchors.verticalCenter: parent.verticalCenter; name: line.it?.icon ?? ""; color: parent.ink; size: 19 }
                            Label { x: line.it?.title ? 11 : 41; anchors.verticalCenter: parent.verticalCenter; width: parent.width - x - key.width - 18; text: line.it?.text ?? ""; color: parent.ink; font.pixelSize: line.it?.title ? 12 : 14 }
                            Label { id: key; anchors { right: parent.right; rightMargin: 11; verticalCenter: parent.verticalCenter } text: line.it?.key ?? ""; dim: true; color: parent.on && line.it?.bad ? "#fff" : Theme.dim }
                            MouseArea { anchors.fill: parent; hoverEnabled: true; enabled: !line.it?.title; onPositionChanged: win.at = line.index; onExited: if (win.at === line.index) win.at = -1; onClicked: win.run(line.index) }
                        }
                    }
                }
            }
        }
    }
}
