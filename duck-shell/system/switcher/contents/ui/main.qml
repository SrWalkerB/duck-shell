import QtQuick
import QtQuick.Effects
import QtQuick.Window
import org.kde.kwin as KWin
import org.kde.kirigami.primitives as P

// Alt + Tab. Roda dentro do KWin, que já sabe a ordem de uso e desenha as miniaturas sem copiar vídeo.
// O look.sh troca DARK e ACCENT pelas escolhas da pessoa.
KWin.TabBoxSwitcher {
    id: box
    readonly property bool dark: "DARK" === "dark"
    readonly property color ink: dark ? "#f8ecec" : "#33191c"
    Window {
        id: win
        readonly property rect area: box.screenGeometry
        readonly property int pad: 36 // espaço para a sombra
        readonly property int rows: Math.ceil(Math.max(1, grid.count) / Math.max(1, Math.floor((area.width - 80) / 258)))
        readonly property int cols: Math.ceil(Math.max(1, grid.count) / rows) // linhas do mesmo tamanho
        // Com muitas janelas as miniaturas encolhem até caber em altura.
        readonly property real zoom: Math.min(1, (area.height * .8 - 36) / Math.max(1, rows * 206))
        visible: box.visible
        flags: Qt.FramelessWindowHint | Qt.BypassWindowManagerHint | Qt.ToolTip
        color: "transparent"
        width: cols * Math.floor(258 * zoom) + 28 + pad * 2; height: rows * Math.floor(206 * zoom) + 28 + pad * 2
        x: area.x + Math.round((area.width - width) / 2); y: area.y + Math.round((area.height - height) / 2)
        RectangularShadow { anchors.fill: glass; radius: glass.radius; offset.y: 8; blur: 28; color: "#73460a14" }
        Rectangle {
            id: glass
            anchors { fill: parent; margins: win.pad }
            radius: 24; color: box.dark ? "#f72c161f" : "#f7fff3ec"; border { width: 1; color: box.dark ? "#33ffdce1" : "#9effffff" }
            GridView {
                id: grid
                anchors { fill: parent; margins: 14 }
                cellWidth: Math.floor(258 * win.zoom); cellHeight: Math.floor(206 * win.zoom)
                interactive: false; focus: true; highlightMoveDuration: 0
                model: box.model; currentIndex: box.currentIndex
                delegate: Item {
                    id: card
                    readonly property bool on: GridView.isCurrentItem
                    width: grid.cellWidth; height: grid.cellHeight
                    Accessible.role: Accessible.ListItem; Accessible.name: model.caption
                    Rectangle { anchors { fill: parent; margins: 4 } radius: 18; color: card.on ? "ACCENT" : "transparent" }
                    KWin.WindowThumbnail { x: 14; y: 14; width: parent.width - 28; height: parent.height - 62; wId: windowId; opacity: minimized ? .55 : 1 }
                    Row {
                        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 14 }
                        spacing: 9
                        P.Icon { width: 22; height: 22; source: model.icon }
                        Text { anchors.verticalCenter: parent.verticalCenter; width: Math.min(implicitWidth, card.width - 60); elide: Text.ElideRight; textFormat: Text.PlainText; text: model.caption; color: card.on ? "#fff" : box.ink; font { family: "Inter"; pixelSize: 14; weight: Font.DemiBold } }
                    }
                    // Só um movimento de verdade escolhe: a caixa abrir embaixo do mouse parado não muda nada.
                    MouseArea { property point last: Qt.point(-1, -1); anchors.fill: parent; hoverEnabled: true; onPositionChanged: e => { const p = mapToGlobal(e.x, e.y); if (last.x >= 0 && (Math.abs(p.x - last.x) + Math.abs(p.y - last.y)) > 2) box.currentIndex = index; last = p; } onExited: last = Qt.point(-1, -1); onClicked: box.model.activate(index) }
                }
            }
        }
        Text { visible: grid.count === 0; anchors.centerIn: parent; text: "Nenhuma janela aberta"; color: box.ink; font { family: "Inter"; pixelSize: 15; weight: Font.DemiBold } }
    }
}
