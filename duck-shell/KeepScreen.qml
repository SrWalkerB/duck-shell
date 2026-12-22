import QtQuick
import QtQuick.Layouts

Dialog {
    onDismissed: Screens.back()
    ColumnLayout {
        width: parent.width; spacing: 8
        Label { text: qsTr("Manter a tela assim?"); font { pixelSize: 18; weight: Font.Bold } }
        Label { Layout.fillWidth: true; wrapMode: Text.Wrap; dim: true; text: qsTr("Se você não responder, ela volta ao que era em %1 s.").arg(Screens.left) }
        RowLayout {
            Layout.topMargin: 12; Layout.alignment: Qt.AlignRight; spacing: 10
            TextButton { text: qsTr("Desfazer"); onClicked: Screens.back() }
            TextButton { primary: true; text: qsTr("Manter"); onClicked: Screens.keep() }
        }
    }
}
