import QtQuick
import Quickshell
import Quickshell.Wayland
import Duck

// Escolha do print, por cima da tela congelada. Arrastar pega um pedaço; Janela e Tela inteira pegam num clique.
PanelWindow {
    id: win
    WlrLayershell.namespace: "duck-capture"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: main ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    readonly property bool main: screen === Quickshell.screens[0]
    readonly property string mode: Ui.capture
    property bool dragging: false
    property rect box: Qt.rect(0, 0, 0, 0)
    property var target: null // janela embaixo do mouse
    readonly property rect shown: mode === "screen" ? (mouse.containsMouse || Quickshell.screens.length === 1 ? Qt.rect(0, 0, width, height) : Qt.rect(0, 0, 0, 0)) : mode === "window" ? (target ? Qt.rect(target.rect.x - screen.x, target.rect.y - screen.y, target.rect.width, target.rect.height) : Qt.rect(0, 0, 0, 0)) : box
    readonly property bool any: shown.width > 0 && shown.height > 0
    function quit() { Ui.capture = ""; Shot.clear(); }
    function whole() { Shot.save(screen.name); quit(); }
    function pick(x, y) { target = mode === "window" ? WindowList.at(Qt.point(x + screen.x, y + screen.y)) : null; }
    onModeChanged: { box = Qt.rect(0, 0, 0, 0); pick(mouse.mouseX, mouse.mouseY); }

    ShotView { anchors.fill: parent; screen: win.screen.name }
    // Escurece tudo em volta do que vai ser pego.
    component Dark: Rectangle { color: "#73140509" }
    Dark { width: parent.width; height: win.any ? Math.max(0, win.shown.y) : parent.height }
    Dark { visible: win.any; y: win.shown.y + win.shown.height; width: parent.width; height: Math.max(0, parent.height - y) }
    Dark { visible: win.any; y: win.shown.y; width: Math.max(0, win.shown.x); height: win.shown.height }
    Dark { visible: win.any; x: win.shown.x + win.shown.width; y: win.shown.y; width: Math.max(0, parent.width - x); height: win.shown.height }
    Rectangle {
        visible: win.any; x: win.shown.x - 2; y: win.shown.y - 2; width: win.shown.width + 4; height: win.shown.height + 4
        color: "transparent"; radius: win.mode === "window" ? 12 : 0; border { width: 2; color: "#fff" }
    }
    Rectangle {
        visible: win.mode === "area" && win.any
        x: win.shown.x; y: win.shown.y > 40 ? win.shown.y - 34 : win.shown.y + 10; width: size.implicitWidth + 18; height: 26; radius: 8; color: "#241318"
        Text { id: size; anchors.centerIn: parent; text: `${Math.round(win.shown.width * win.screen.devicePixelRatio)} × ${Math.round(win.shown.height * win.screen.devicePixelRatio)}`; color: "#fff"; font { family: Theme.font; pixelSize: 13; weight: Font.DemiBold } }
    }
    MouseArea {
        id: mouse
        property point from
        anchors.fill: parent; hoverEnabled: true; cursorShape: win.mode === "area" ? Qt.CrossCursor : Qt.ArrowCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onPressed: e => { if (e.button === Qt.RightButton) return win.quit(); from = Qt.point(e.x, e.y); win.dragging = win.mode === "area"; }
        onPositionChanged: e => { if (win.dragging) win.box = Qt.rect(Math.min(from.x, e.x), Math.min(from.y, e.y), Math.abs(e.x - from.x), Math.abs(e.y - from.y)); else win.pick(e.x, e.y); }
        onReleased: e => {
            if (e.button !== Qt.LeftButton) return;
            const drag = win.dragging; win.dragging = false;
            if (win.mode === "screen") return win.whole();
            if (win.mode === "window") { if (win.target) { Shot.saveWindow(win.target.uuid); win.quit(); } return; }
            if (drag && win.box.width > 4 && win.box.height > 4) { Shot.save(win.screen.name, win.box); win.quit(); } else win.box = Qt.rect(0, 0, 0, 0);
        }
    }
    FocusScope {
        anchors.fill: parent; focus: true
        Keys.onPressed: e => {
            const i = ["area", "window", "screen"].indexOf(win.mode);
            if (e.key === Qt.Key_Escape) win.quit(); else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) win.whole(); else if (e.key === Qt.Key_Tab) Ui.capture = ["area", "window", "screen"][(i + 1) % 3];
        }
        Glass {
            id: bar
            visible: win.main; opacity: win.dragging ? 0 : 1
            anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 32 }
            width: tools.width + 24; height: 56; radius: 20; color: Theme.panel
            Behavior on opacity { NumberAnimation { duration: Theme.ms(120) } }
            MouseArea { anchors.fill: parent; hoverEnabled: true }
            Row {
                id: tools; anchors.centerIn: parent; spacing: 14
                Segment { value: win.mode; options: [["area", qsTr("Pedaço")], ["window", qsTr("Janela")], ["screen", qsTr("Tela inteira")]]; onPicked: v => Ui.capture = v }
                Label { anchors.verticalCenter: parent.verticalCenter; dim: true; text: win.mode === "area" ? qsTr("Arraste para escolher. Enter pega a tela inteira.") : win.mode === "window" ? qsTr("Clique na janela") : qsTr("Clique em qualquer lugar") }
                RoundButton { anchors.verticalCenter: parent.verticalCenter; icon: "x"; hint: qsTr("Cancelar"); flat: true; onClicked: win.quit() }
            }
        }
    }
}
