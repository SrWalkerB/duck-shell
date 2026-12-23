import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: win
    screen: Ui.screen
    WlrLayershell.namespace: "duck-power"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    readonly property var choices: [[qsTr("Bloquear"), "lock", Session.lock], [qsTr("Suspender"), "moon", Session.suspend], [qsTr("Sair"), "logout", Session.logout], [qsTr("Reiniciar"), "reload", Session.reboot], [qsTr("Desligar"), "power", Session.off]]
    readonly property int tile: Math.max(76, Math.min(128, (width - 152) / 5)) // em tela estreita os botões encolhem para os cinco caberem
    Rectangle { anchors.fill: parent; color: "#8c1e080f"; opacity: box.shown; MouseArea { anchors.fill: parent; onClicked: Ui.close() } }
    Glass {
        id: box
        property real shown: 0
        readonly property bool gone: Ui.leaving
        anchors.centerIn: parent; width: col.implicitWidth + 56; height: col.implicitHeight + 56; radius: 26; color: Theme.panel
        opacity: shown; scale: .92 + .08 * shown
        NumberAnimation on shown { id: rise; running: true; to: 1; duration: Theme.ms(200); easing.type: Easing.OutCubic }
        onGoneChanged: if (gone) { rise.stop(); fade.start(); } else { fade.stop(); rise.start(); }
        NumberAnimation { id: fade; target: box; property: "shown"; to: 0; duration: Theme.ms(120) }
        MouseArea { anchors.fill: parent }
        ColumnLayout {
            id: col
            anchors.centerIn: parent; spacing: 20
            RowLayout { Label { Layout.fillWidth: true; text: qsTr("Desligar o computador?"); font { pixelSize: 22; weight: Font.Bold } } TextButton { text: qsTr("Cancelar"); onClicked: Ui.close() } }
            Row {
                id: row
                property int at: 4
                spacing: 12; focus: true
                Keys.onEscapePressed: Ui.close()
                Keys.onLeftPressed: at = Math.max(0, at - 1)
                Keys.onRightPressed: at = Math.min(4, at + 1)
                Keys.onReturnPressed: run(at); Keys.onEnterPressed: run(at)
                function run(i) { if (Ui.leaving) return; const f = win.choices[i][2]; Ui.close(); f(); }
                Repeater {
                    model: win.choices
                    Rectangle {
                        id: c
                        required property var modelData
                        required property int index
                        width: win.tile; height: win.tile; radius: 22
                        color: m.containsMouse || row.at === index ? Theme.hover : Theme.sunk
                        scale: m.pressed ? .96 : 1
                        Behavior on color { ColorAnimation { duration: Theme.ms(120) } }
                        Accessible.role: Accessible.Button; Accessible.name: modelData[0]
                        Icon { anchors.horizontalCenter: parent.horizontalCenter; y: c.height * .22; name: c.modelData[1]; size: win.tile < 110 ? 28 : 36; stroke: 1.5 }
                        Label { anchors.horizontalCenter: parent.horizontalCenter; y: c.height * .64; text: c.modelData[0]; bold: true; font.pixelSize: win.tile < 110 ? 13 : 15 }
                        MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onEntered: row.at = c.index; onClicked: row.run(c.index) }
                    }
                }
            }
        }
    }
}
