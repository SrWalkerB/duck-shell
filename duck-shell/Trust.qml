import QtQuick
import QtQuick.Layouts

// Um atalho (.desktop) que ninguém conhece ainda: mostra o que ele vai rodar antes de abrir.
Dialog {
    id: box
    readonly property var it: Desktop.doubts[0] ?? null
    boxWidth: 480
    onDismissed: Desktop.doubts = Desktop.doubts.slice(1)
    ColumnLayout {
        width: parent.width; spacing: 10
        Label { Layout.fillWidth: true; wrapMode: Text.Wrap; maximumLineCount: 2; text: qsTr("Confiar em \"%1\"?").arg(box.it?.path.split("/").pop() ?? ""); font { pixelSize: 18; weight: Font.Bold } }
        Label { Layout.fillWidth: true; wrapMode: Text.Wrap; dim: true; text: qsTr("Este atalho roda o comando abaixo no seu computador. Só aceite se você sabe de onde ele veio.") }
        Rectangle {
            Layout.fillWidth: true; implicitHeight: Math.min(160, cmd.implicitHeight + 20); radius: 12; color: Theme.sunk
            Flickable {
                anchors { fill: parent; margins: 10 } contentHeight: cmd.implicitHeight; clip: true
                Label { id: cmd; width: parent.width; wrapMode: Text.WrapAnywhere; elide: Text.ElideNone; text: box.it?.command ?? ""; font { family: "monospace"; pixelSize: 13 } }
            }
        }
        RowLayout {
            Layout.topMargin: 12; Layout.alignment: Qt.AlignRight; spacing: 10
            TextButton { text: qsTr("Não abrir"); onClicked: box.dismissed() }
            TextButton { primary: true; text: qsTr("Confiar e abrir"); onClicked: Desktop.trust() }
        }
    }
}
