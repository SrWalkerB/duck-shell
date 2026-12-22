import QtQuick
import QtQuick.Layouts
import Quickshell

// Mandaram fechar um app que parou de responder.
Dialog {
    id: box
    readonly property var app: Windows.frozen
    function done() { Windows.frozen = null; }
    onDismissed: done()
    RowLayout {
        width: parent.width; spacing: 16
        Image { Layout.alignment: Qt.AlignTop; Layout.preferredWidth: 48; Layout.preferredHeight: 48; sourceSize: Qt.size(96, 96); source: Quickshell.iconPath(box.app?.icon ?? "", "application-x-executable") }
        ColumnLayout {
            Layout.fillWidth: true; spacing: 8
            Label { Layout.fillWidth: true; wrapMode: Text.Wrap; text: qsTr("%1 não está respondendo").arg(box.app?.name ?? qsTr("O app")); font { pixelSize: 18; weight: Font.Bold } }
            Label { Layout.fillWidth: true; wrapMode: Text.Wrap; dim: true; text: qsTr("Dá para esperar mais um pouco ou encerrar agora. Ao encerrar, o que não foi salvo se perde.") }
            RowLayout {
                Layout.topMargin: 12; Layout.alignment: Qt.AlignRight; spacing: 10
                TextButton { text: qsTr("Esperar"); onClicked: box.done() }
                TextButton { primary: true; text: qsTr("Encerrar"); onClicked: { Quickshell.execDetached(["kill", "-9", String(box.app.pid)]); box.done(); } }
            }
        }
    }
}
