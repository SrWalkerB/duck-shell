import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

// Volume no meio da tela, embaixo, quando muda pelo teclado ou pela barra.
PanelWindow {
    WlrLayershell.namespace: "notification"
    WlrLayershell.layer: WlrLayer.Overlay
    anchors.bottom: true
    margins.bottom: 88
    exclusionMode: ExclusionMode.Ignore
    implicitWidth: 408; implicitHeight: 120
    color: "transparent"
    mask: Region {}
    Glass {
        anchors { fill: parent; margins: 34 }
        radius: 20; color: Theme.panel
        Slide { anchors { fill: parent; leftMargin: 20; rightMargin: 20 } rolls: true; hint: qsTr("Volume"); icon: Sound.icon; value: Sound.volume; dimmed: Sound.muted }
    }
}
