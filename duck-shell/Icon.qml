import QtQuick
import QtQuick.Window

// Desenho em SVG numa grade de 24, igual ao mock. Recebe o nome do Icons.qml ou o traço direto.
Image {
    id: icon
    property string name
    property string path: Icons.all[name] ?? ""
    property color color: Theme.ink
    property real size: 18
    property real stroke: 1.7
    width: size; height: size
    sourceSize: Qt.size(size * Screen.devicePixelRatio, size * Screen.devicePixelRatio)
    source: !path ? "" : "data:image/svg+xml;utf8," + encodeURIComponent(`<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="rgb(${Math.round(color.r * 255)},${Math.round(color.g * 255)},${Math.round(color.b * 255)})" stroke-opacity="${color.a}" stroke-width="${stroke}" stroke-linecap="round" stroke-linejoin="round"><path d="${path}"/></svg>`)
}
