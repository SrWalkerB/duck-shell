import QtQuick
import QtQuick.Layouts

Dialog {
    onDismissed: Screens.back()
    ColumnLayout {
        width: parent.width; spacing: 8
        Label { text: "Manter a tela assim?"; font { pixelSize: 18; weight: Font.Bold } }
        Label { Layout.fillWidth: true; wrapMode: Text.Wrap; dim: true; text: `Se você não responder, ela volta ao que era em ${Screens.left} s.` }
        RowLayout {
            Layout.topMargin: 12; Layout.alignment: Qt.AlignRight; spacing: 10
            TextButton { text: "Voltar"; onClicked: Screens.back() }
            TextButton { primary: true; text: "Manter"; onClicked: Screens.keep() }
        }
    }
}
