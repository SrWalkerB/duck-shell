import QtQuick
import Quickshell
import Quickshell.Wayland

// Papel de parede e, na primeira tela, os ícones da área de trabalho.
PanelWindow {
    id: win
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "desktop" // é por este nome que o KWin sabe que não é uma janela comum
    WlrLayershell.keyboardFocus: first && Store.data.deskIcons ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    readonly property bool first: screen === Quickshell.screens[0]
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "#2a1a22"
    // A foto nova só entra depois de carregada, por cima da antiga.
    readonly property url wanted: Theme.wallpaper
    component Photo: Image { anchors.fill: parent; fillMode: Image.PreserveAspectCrop; sourceSize: Qt.size(parent.width * win.screen.devicePixelRatio, 0); asynchronous: true; cache: false }
    Photo { id: old; source: Qt.resolvedUrl("assets/wallpaper.jpg") }
    Photo {
        id: next; opacity: 0
        source: win.wanted
        onStatusChanged: if (status === Image.Ready) fade.restart(); else if (status === Image.Error) Ui.say("brush", qsTr("Não deu para abrir esta imagem"))
        NumberAnimation on opacity { id: fade; running: false; from: 0; to: 1; duration: Theme.ms(320); onFinished: old.source = "" }
    }
    onWantedChanged: if (next.status === Image.Ready) old.source = next.source
    MouseArea { anchors.fill: parent; enabled: !desk.active; acceptedButtons: Qt.RightButton; onClicked: e => Ui.menu = { x: e.x, y: e.y, screen: win.screen, items: [{ icon: "brush", text: qsTr("Papel de parede"), run: () => Ui.openSettings("look") }, { icon: "gear", text: qsTr("Configurações"), run: () => Ui.openSettings() }] } }
    Loader {
        id: desk
        active: win.first && Store.data.deskIcons
        anchors { fill: parent; leftMargin: 14; rightMargin: 14; topMargin: 58; bottomMargin: Store.data.dockHide === "never" ? Theme.iconSize + 60 : 20 }
        sourceComponent: Desk { host: win; focus: true }
        focus: true
    }
}
