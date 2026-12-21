import QtQuick
import QtQuick.Layouts

RowLayout {
    Layout.fillWidth: true
    spacing: 10
    Rectangle { implicitWidth: 34; implicitHeight: 34; radius: 17; color: Theme.accent; Label { anchors.centerIn: parent; text: Session.user.charAt(0).toUpperCase(); color: "#fff"; bold: true } }
    Label { Layout.fillWidth: true; text: Session.user; bold: true }
    RoundButton { icon: "lock"; hint: "Bloquear"; onClicked: { Ui.close(); Session.lock(); } }
    RoundButton { icon: "gear"; hint: "Configurações"; onClicked: Ui.openSettings() }
    RoundButton { icon: "power"; hint: "Desligar"; onClicked: Ui.show("power") }
}
