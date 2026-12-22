import QtQuick
import QtQuick.Layouts
import Quickshell

Dialog {
    id: box
    function done() { Desktop.emptying = false; }
    onDismissed: done()
    ColumnLayout {
        width: parent.width; spacing: 8
        Label { text: qsTr("Esvaziar a lixeira?"); font { pixelSize: 18; weight: Font.Bold } }
        Label { Layout.fillWidth: true; wrapMode: Text.Wrap; dim: true; text: qsTr("Os arquivos somem de vez. Não dá para desfazer.") }
        RowLayout {
            Layout.topMargin: 12; Layout.alignment: Qt.AlignRight; spacing: 10
            TextButton { text: qsTr("Cancelar"); onClicked: box.done() }
            TextButton { primary: true; text: qsTr("Esvaziar"); onClicked: { Quickshell.execDetached(["sh", Quickshell.shellPath("empty-trash.sh")]); box.done(); } }
        }
    }
}
