pragma Singleton
import QtQuick
import Quickshell

// Cores, medidas e tempos. Os valores vêm do mock/style.css.
Singleton {
    readonly property bool dark: Store.data.dark
    readonly property color accent: Store.data.accent
    readonly property color accentText: dark ? Qt.tint(accent, "#8cffffff") : accent
    readonly property color ink: dark ? "#f8ecec" : "#33191c"
    readonly property color dim: dark ? "#cdb2b8" : "#6d4a51"
    readonly property color window: dark ? "#2a1a22" : "#fffdfb"
    readonly property color side: dark ? "#35222b" : "#fdf4ee"
    readonly property color line: dark ? "#2effdce1" : "#29460a14"
    readonly property color edge: dark ? "#33ffdce1" : "#9effffff"
    readonly property color sunk: dark ? "#1affe6e8" : "#17782828"
    readonly property color rail: dark ? "#3dffe6e8" : "#33782828"
    readonly property color field: dark ? "#e61e1016" : "#f2fffdfb"
    readonly property color danger: "#d3304a"
    readonly property color shadow: "#66460a14"
    readonly property color hover: Qt.alpha(accent, dark ? .38 : .13)
    // Sem desfoque atrás, o vidro fica quase sólido para continuar legível.
    property bool blur: false
    readonly property real glassAlpha: blur ? Store.data.glass : .93
    readonly property color glass: dark ? Qt.rgba(44/255, 22/255, 31/255, glassAlpha) : Qt.rgba(1, 243/255, 236/255, glassAlpha)

    readonly property color panel: Qt.alpha(glass, blur ? Math.max(.94, glassAlpha) : 1) // sem desfoque, o texto da janela de trás apareceria

    readonly property url wallpaper: Store.data.wallpaper ? "file://" + Store.data.wallpaper.split("/").map(encodeURIComponent).join("/") : Qt.resolvedUrl("assets/wallpaper.jpg")
    readonly property string font: "Inter"
    readonly property int iconSize: Store.data.iconSize
    function ms(t) { return Math.round(t * Store.data.motion); }
}
