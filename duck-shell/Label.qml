import QtQuick

Text {
    property bool dim: false
    property bool bold: false
    color: dim ? Theme.dim : Theme.ink
    elide: Text.ElideRight
    font { family: Theme.font; pixelSize: dim ? 13 : 14; weight: bold ? Font.DemiBold : Font.Normal }
}
