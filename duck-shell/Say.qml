import QtQuick
import Quickshell
import Quickshell.Wayland

// Mensagem curta, sem botão: "copiado", "já existe um item com esse nome".
PanelWindow {
    WlrLayershell.namespace: "notification"
    WlrLayershell.layer: WlrLayer.Overlay
    anchors.bottom: true
    margins.bottom: 88
    exclusionMode: ExclusionMode.Ignore
    implicitWidth: 720; implicitHeight: 116
    color: "transparent"
    mask: Region {}
    Glass {
        id: box
        anchors.centerIn: parent
        width: Math.min(row.implicitWidth + 40, 652); height: 48; radius: 20; color: Theme.panel
        NumberAnimation on opacity { from: 0; to: 1; duration: Theme.ms(140) }
        Row {
            id: row; anchors.centerIn: parent; spacing: 11
            Icon { anchors.verticalCenter: parent.verticalCenter; name: Ui.said?.icon ?? ""; size: 20 }
            Label { width: Math.min(implicitWidth, 580); text: Ui.said?.text ?? ""; font.weight: Font.DemiBold }
        }
    }
}
