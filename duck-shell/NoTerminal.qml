import QtQuick
import QtQuick.Layouts

// Pediram um terminal e o computador não tem nenhum. Só instala se a pessoa aceitar.
Dialog {
    id: box
    function done() { Apps.asking = false; }
    onDismissed: done()
    ColumnLayout {
        width: parent.width; spacing: 8
        Label { text: qsTr("Nenhum terminal instalado"); font { pixelSize: 18; weight: Font.Bold } }
        Label { Layout.fillWidth: true; wrapMode: Text.Wrap; dim: true; text: qsTr("O Ptyxis é o terminal do Fedora. Quer instalar? O sistema vai pedir a sua senha.") }
        RowLayout {
            Layout.topMargin: 12; Layout.alignment: Qt.AlignRight; spacing: 10
            TextButton { text: qsTr("Agora não"); onClicked: box.done() }
            TextButton { primary: true; text: qsTr("Instalar"); onClicked: Apps.installTerminal() }
        }
    }
}
