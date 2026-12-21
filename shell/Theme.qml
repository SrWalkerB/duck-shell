pragma Singleton
import QtQuick
import Quickshell

// Todas as cores e medidas do shell ficam aqui.
Singleton {
    readonly property color bar: "#000000"
    readonly property color surface: "#e61c1c1f"
    readonly property color hover: "#26ffffff"
    readonly property color text: "#ffffff"
    readonly property color dim: "#8affffff"
    readonly property color accent: "#3584e4"
    readonly property string font: "Inter"
    readonly property int barHeight: 32
    readonly property int iconSize: 48
    readonly property int radius: 20

    // Apps fixados: IDs dos arquivos .desktop
    readonly property var pinned: ["org.gnome.Nautilus", "foot", "org.gnome.TextEditor", "org.gnome.Calculator"]
}
