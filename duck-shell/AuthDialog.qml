import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets

// Senha de administrador: aparece quando um app pede para mexer no sistema.
Dialog {
    id: d
    property var flow
    onDismissed: flow?.cancelAuthenticationRequest()
    ColumnLayout {
        width: parent.width; spacing: 16
        RowLayout {
            spacing: 14
            Rectangle { implicitWidth: 46; implicitHeight: 46; radius: 15; color: Theme.accent; Icon { anchors.centerIn: parent; name: "lock"; size: 24; color: "#fff" } }
            Label { Layout.fillWidth: true; text: qsTr("Permitir esta mudança?"); font { pixelSize: 20; weight: Font.Bold } }
        }
        Label { Layout.fillWidth: true; text: d.flow?.message ?? ""; wrapMode: Text.Wrap; maximumLineCount: 5 }
        Field {
            id: pass
            icon: "lock"; secret: !(d.flow?.responseVisible ?? false); placeholder: qsTr("Sua senha")
            enabled: d.flow?.isResponseRequired ?? false; opacity: enabled ? 1 : .6
            onEnabledChanged: if (enabled) input.forceActiveFocus()
            onAccepted: if (enabled) { d.flow.submit(text); text = ""; }
            Component.onCompleted: input.forceActiveFocus()
        }
        Label { Layout.fillWidth: true; visible: text; wrapMode: Text.Wrap; color: d.flow?.failed ? Theme.danger : Theme.dim; text: d.flow?.failed ? qsTr("Senha errada. Tente de novo.") : d.flow?.supplementaryMessage ?? "" }
        RowLayout {
            Item { Layout.fillWidth: true }
            TextButton { text: qsTr("Cancelar"); onClicked: d.dismissed() }
            TextButton { text: qsTr("Permitir"); primary: true; onClicked: pass.accepted() }
        }
    }
}
