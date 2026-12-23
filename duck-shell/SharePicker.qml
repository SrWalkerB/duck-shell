import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Duck
import org.kde.pipewire as PipeWire

// Um app pediu para ver a tela: a pessoa escolhe o que ele vai receber.
Dialog {
    id: d
    readonly property var ask: Share.request
    readonly property var choices: [
        ...(ask.screens ? Quickshell.screens.map((s, i) => ({ key: "s" + s.name, screen: s.name, window: "", name: Quickshell.screens.length > 1 ? qsTr("Tela %1").arg(i + 1) : qsTr("Tela inteira"), note: `${s.width} × ${s.height}`, icon: "" })) : []),
        ...(ask.windows ? Windows.list.map(w => ({ key: "w" + w.uuid, screen: "", window: w.uuid, name: w.title, note: Apps.find(w.appId)?.name ?? w.appId, icon: w.appId, minimized: w.minimized })) : [])]
    property var picked: []
    boxWidth: Math.min(820, width - 80)
    onDismissed: Share.cancel()
    function pick(c) { picked = picked.includes(c.key) ? picked.filter(k => k !== c.key) : ask.multiple ? [...picked, c.key] : [c.key]; }
    function done() { const p = choices.filter(c => picked.includes(c.key)); if (p.length) Share.choose(p.map(c => c.screen).filter(s => s), p.map(c => c.window).filter(w => w)); }
    ColumnLayout {
        width: parent.width; spacing: 16; focus: true
        Keys.onReturnPressed: d.done(); Keys.onEnterPressed: d.done()
        Label { Layout.fillWidth: true; text: qsTr("O que você quer mostrar?"); font { pixelSize: 22; weight: Font.Bold } }
        Label { Layout.fillWidth: true; dim: true; wrapMode: Text.Wrap; text: qsTr("%1 vai receber a imagem do que você escolher.").arg(Apps.find(d.ask.app)?.name ?? qsTr("Um app")) + (d.ask.multiple ? " " + qsTr("Dá para marcar mais de um.") : "") }
        Flickable {
            Layout.fillWidth: true; implicitHeight: Math.min(grid.height, 470); contentHeight: grid.height; clip: true
            Grid {
                id: grid
                columns: 3; spacing: 12
                Repeater {
                    model: ScriptModel { values: d.choices; objectProp: "key" } // um título que muda não recria os cartões
                    Rectangle {
                        id: c
                        required property var modelData
                        readonly property bool on: d.picked.includes(modelData.key)
                        width: (d.boxWidth - 56 - 24) / 3; height: 208; radius: 18
                        color: on || m.containsMouse ? Theme.hover : Theme.sunk; border { width: on ? 2 : 0; color: Theme.accent }
                        Accessible.role: Accessible.RadioButton; Accessible.name: modelData.name; Accessible.checked: on
                        ClippingRectangle {
                            x: 10; y: 10; width: parent.width - 20; height: 134; radius: 10; color: Theme.line
                            // A tela é só um desenho: ao vivo ela mostraria esta própria caixa.
                            Image { visible: c.modelData.screen; anchors.fill: parent; source: "assets/wallpaper.jpg"; sourceSize.width: 480; fillMode: Image.PreserveAspectCrop; asynchronous: true; Icon { anchors.centerIn: parent; name: "screen"; size: 44; color: "#fff" } }
                            Stream { id: cast; window: c.modelData.minimized ? "" : c.modelData.window }
                            PipeWire.PipeWireSourceItem { id: live; anchors.fill: parent; nodeId: cast.node; opacity: ready ? 1 : 0 }
                            IconImage { visible: !live.ready && c.modelData.icon; anchors.centerIn: parent; implicitSize: 48; source: c.modelData.icon ? Apps.icon(c.modelData.icon) : "" }
                        }
                        Label { x: 12; y: 154; width: parent.width - 24; text: c.modelData.name; bold: true }
                        Label { x: 12; y: 176; width: parent.width - 24; text: c.modelData.note; dim: true }
                        MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: d.pick(c.modelData); onDoubleClicked: { if (!c.on) d.pick(c.modelData); d.done(); } }
                    }
                }
            }
        }
        RowLayout {
            Item { Layout.fillWidth: true }
            TextButton { text: qsTr("Não mostrar"); onClicked: d.dismissed() }
            TextButton { text: qsTr("Compartilhar"); primary: true; enabled: d.picked.length > 0; opacity: enabled ? 1 : .5; onClicked: d.done() }
        }
    }
}
