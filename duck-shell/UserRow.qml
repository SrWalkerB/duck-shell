import QtQuick
import QtQuick.Layouts

RowLayout {
    Layout.fillWidth: true
    spacing: 10
    Rectangle { implicitWidth: 34; implicitHeight: 34; radius: 17; color: Theme.accent; Label { anchors.centerIn: parent; text: Session.user.charAt(0).toUpperCase(); color: "#fff"; bold: true } }
    Label { Layout.fillWidth: true; text: Session.user; bold: true }
    RoundButton { icon: "lock"; hint: qsTr("Bloquear"); onClicked: { Ui.close(); Session.lock(); } }
    RoundButton { icon: "gear"; hint: qsTr("Configurações"); onClicked: Ui.openSettings() }
    RoundButton { icon: "power"; hint: qsTr("Desligar"); onClicked: Ui.show("power") }
}
