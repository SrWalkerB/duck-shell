import QtQuick

Text {
    property bool dim: false
    property bool bold: false
    color: dim ? Theme.dim : Theme.ink
    elide: Text.ElideRight
    textFormat: Text.PlainText // títulos, redes e arquivos vêm de fora: com HTML ligado, um site poderia fazer o shell buscar uma imagem
    font { family: Theme.font; pixelSize: dim ? 13 : 14; weight: bold ? Font.DemiBold : Font.Normal }
}
