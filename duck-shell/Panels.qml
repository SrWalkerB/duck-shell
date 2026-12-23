import QtQuick
import Quickshell
import Quickshell.Wayland

// Janela transparente que segura o painel aberto. Só existe enquanto há painel; clicar fora ou Esc fecha.
PanelWindow {
    id: win
    screen: Ui.screen
    WlrLayershell.namespace: "duck-panel"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    // A barra e a dock continuam clicáveis com um painel aberto.
    mask: Region { item: free }
    Item { id: free; anchors { fill: parent; topMargin: 46; bottomMargin: Store.data.dockHide === "never" ? Theme.iconSize + 56 : 0 } }
    color: "transparent"
    readonly property string kind: Ui.open
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; onPressed: Ui.close() }
    Loader { Component.onCompleted: setSource("BlurOn.qml", { win: win, a: box }) }

    FocusScope {
        id: scope
        anchors.fill: parent; focus: true
        Keys.onEscapePressed: Ui.page && win.kind === "quick" ? Ui.page = "" : Ui.close()
        Glass {
            id: box
            property real shown: 0
            readonly property bool gone: Ui.leaving
            color: Theme.panel; radius: 18
            x: win.kind === "apps" ? Ui.edge : win.kind === "cal" ? (parent.width - width) / 2 : parent.width - width - Ui.edge
            y: 48
            width: (body.item?.wide ?? 0) + 32; height: Math.min(free.height - 12, (body.item?.implicitHeight ?? 0) + 32)
            clip: false
            opacity: shown; scale: .9 + .1 * shown
            transformOrigin: win.kind === "apps" ? Item.TopLeft : win.kind === "cal" ? Item.Top : Item.TopRight
            Behavior on height { enabled: box.shown === 1; NumberAnimation { duration: Theme.ms(200); easing.type: Easing.OutCubic } }
            NumberAnimation on shown { id: rise; running: true; to: 1; duration: Theme.ms(180); easing.type: Easing.OutCubic }
            onGoneChanged: if (gone) { rise.stop(); fade.start(); } else { fade.stop(); rise.start(); } // reaberto no meio da saída: sem isto ficava invisível, segurando o teclado
            NumberAnimation { id: fade; target: box; property: "shown"; to: 0; duration: Theme.ms(120); easing.type: Easing.InCubic }
            MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }
            Item {
                anchors { fill: parent; margins: 16 }
                clip: true
                // Rola quando não cabe, como em uma lista comprida de aparelhos ou de apps com som.
                Flickable { id: roll; anchors.fill: parent; contentHeight: body.item?.implicitHeight ?? 0; interactive: contentHeight > height + 1; boundsBehavior: Flickable.StopAtBounds
                Loader { id: body; focus: true; width: roll.width; source: ({ apps: "AppsPanel.qml", quick: "QuickPanel.qml", cal: "CalendarPanel.qml", back: "BackgroundPanel.qml" })[win.kind] ?? "" } }
            }
        }
    }
}
