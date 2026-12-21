//@ pragma UseQApplication
//@ pragma IconTheme Papirus-Dark
import QtQuick
import Quickshell
import Quickshell.Io

ShellRoot {
    id: root
    property bool launcherOpen: false

    Variants {
        model: Quickshell.screens
        Scope {
            id: perScreen
            required property var modelData
            Bar { screen: perScreen.modelData; onAppsClicked: root.launcherOpen = !root.launcherOpen }
            Dock { screen: perScreen.modelData; onAppsClicked: root.launcherOpen = !root.launcherOpen }
        }
    }

    Loader {
        active: root.launcherOpen
        sourceComponent: Launcher { onDismissed: root.launcherOpen = false }
    }

    IpcHandler {
        target: "launcher"
        function toggle(): void { root.launcherOpen = !root.launcherOpen; }
    }
}
