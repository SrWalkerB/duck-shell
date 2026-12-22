import QtQuick
import QtQuick.Layouts

// Senha de um pendrive protegido.
Dialog {
    id: d
    property bool trying: false
    onDismissed: Disks.asking = null
    Connections { target: Disks; function onWrongChanged() { if (Disks.wrong) { d.trying = false; pass.text = ""; pass.input.forceActiveFocus(); } } }
    function go() { if (!pass.text || trying) return; trying = true; Disks.unlock(pass.text); }
    ColumnLayout {
        width: parent.width; spacing: 16
        RowLayout {
            spacing: 14
            Rectangle { implicitWidth: 46; implicitHeight: 46; radius: 15; color: Theme.accent; Icon { anchors.centerIn: parent; name: "lock"; size: 24; color: "#fff" } }
            ColumnLayout { spacing: 2; Label { Layout.fillWidth: true; text: qsTr("Digite a senha do disco"); font { pixelSize: 20; weight: Font.Bold } } Label { Layout.fillWidth: true; dim: true; textFormat: Text.PlainText; text: Disks.asking?.name ?? "" } }
        }
        Field { id: pass; icon: "lock"; secret: true; placeholder: qsTr("Senha"); enabled: !d.trying; opacity: enabled ? 1 : .6; onAccepted: d.go(); Component.onCompleted: input.forceActiveFocus() }
        Label { Layout.fillWidth: true; visible: text; color: Disks.wrong ? Theme.danger : Theme.dim; text: d.trying ? qsTr("Abrindo…") : Disks.wrong ? qsTr("Senha errada. Tente de novo.") : "" }
        RowLayout {
            Item { Layout.fillWidth: true }
            TextButton { text: qsTr("Cancelar"); onClicked: d.dismissed() }
            TextButton { text: qsTr("Abrir"); primary: true; onClicked: d.go() }
        }
    }
}
