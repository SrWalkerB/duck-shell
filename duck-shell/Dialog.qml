import QtQuick
import Quickshell
import Quickshell.Wayland

// Caixa no meio da tela, com o fundo escurecido. Esc ou clicar fora chama dismissed().
PanelWindow {
    id: win
    property int boxWidth: 420
    default property alias content: inner.data
    signal dismissed()
    WlrLayershell.namespace: "duck-dialog"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    Rectangle { anchors.fill: parent; color: "#8c1e080f"; opacity: box.shown; MouseArea { anchors.fill: parent; onClicked: win.dismissed() } }
    FocusScope {
        anchors.fill: parent; focus: true
        Keys.onEscapePressed: win.dismissed()
        Glass {
            id: box
            property real shown: 0
            anchors.centerIn: parent; width: win.boxWidth; height: inner.childrenRect.height + 56; radius: 26; color: Theme.panel
            opacity: shown; scale: .92 + .08 * shown
            NumberAnimation on shown { running: true; to: 1; duration: Theme.ms(200); easing.type: Easing.OutCubic }
            MouseArea { anchors.fill: parent }
            Item { id: inner; x: 28; y: 28; width: parent.width - 56; height: childrenRect.height }
        }
    }
}
