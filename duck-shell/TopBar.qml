import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Services.SystemTray
import Quickshell.Services.UPower
import Duck

// Três pílulas: apps e áreas à esquerda, relógio no meio, situação do computador à direita.
PanelWindow {
    id: bar
    WlrLayershell.namespace: "dock"
    anchors { top: true; left: true; right: true }
    implicitHeight: 80 // a barra ocupa 46; o resto é espaço para a sombra não ser cortada
    exclusiveZone: 46
    color: "transparent"
    mask: region
    Region { id: region; Region { item: left } Region { item: mid } Region { item: right } }
    Loader { Component.onCompleted: setSource("BlurOn.qml", { win: bar, a: left, b: mid, c: right }) }
    SystemClock { id: clock; precision: SystemClock.Minutes }
    readonly property bool here: Ui.screen === bar.screen && !Ui.leaving
    function toggle(name) { Ui.toggle(name, bar.screen); }

    Glass {
        id: left
        x: 20; y: 6; width: start.width + 6; height: 34; radius: 17
        Row {
            id: start; x: 3; y: 4; spacing: 2
            Pill { hint: "Aplicativos"; current: bar.here && Ui.open === "apps"; onClicked: bar.toggle("apps"); Icon { name: "grid"; color: parent.parent.current ? "#fff" : Theme.ink } }
            Rectangle { width: 1; height: 16; y: 5; color: Theme.line }
            Item {
                width: areas.width; height: 26
                Rectangle { x: Windows.desktop * 38; width: 36; height: 26; radius: 13; color: Theme.accent; Behavior on x { NumberAnimation { duration: Theme.ms(260); easing.type: Easing.OutCubic } } }
                Row {
                    id: areas; spacing: 2
                    Repeater {
                        model: Windows.desktops.length
                        Pill {
                            id: area
                            required property int index
                            width: 36; hint: "Área de trabalho " + (index + 1)
                            onClicked: Windows.goDesktop(index)
                            onScrolled: s => Windows.goDesktop(Windows.desktop - s)
                            Text { text: area.index + 1; color: Windows.desktop === area.index ? "#fff" : Theme.ink; font { family: Theme.font; pixelSize: 14; weight: Font.Bold } }
                        }
                    }
                }
            }
        }
    }
    Glass {
        id: mid
        anchors.horizontalCenter: parent.horizontalCenter
        y: 6; width: time.width + 6; height: 34; radius: 17
        Pill { id: time; x: 3; y: 4; hint: "Calendário e avisos"; current: bar.here && Ui.open === "cal"; text: Qt.locale("pt_BR").toString(clock.date, "ddd, d MMM  HH:mm"); onClicked: bar.toggle("cal") }
        Rectangle { visible: Notices.unread; anchors { right: parent.right; top: parent.top; margins: -1 } width: 11; height: 11; radius: 6; color: Theme.accent; border { width: 2; color: "#fff" } }
    }
    Glass {
        id: right
        anchors { right: parent.right; rightMargin: 20 }
        y: 6; width: status.width + 6; height: 34; radius: 17
        Behavior on width { NumberAnimation { duration: Theme.ms(180); easing.type: Easing.OutCubic } }
        Row {
            id: status; x: 3; y: 4; spacing: 2
            Pill { hint: "Busca rápida"; current: Ui.search; onClicked: Actions.run("search"); Icon { name: "search"; color: Ui.search ? "#fff" : Theme.ink } }
            // Fica à vista enquanto alguém recebe a imagem da tela; um clique corta.
            Pill { visible: Share.active.length > 0; current: true; hint: "Sua tela está sendo mostrada. Clique para parar"; onClicked: Share.stop(); Row { spacing: 6; Icon { name: "share"; anchors.verticalCenter: parent.verticalCenter; color: "#fff" } Text { text: "Parar"; color: "#fff"; font { family: Theme.font; pixelSize: 13; weight: Font.DemiBold } } } }
            Pill {
                visible: Background.list.length > 0; hint: "Apps em segundo plano"
                current: bar.here && Ui.open === "back"; onClicked: bar.toggle("back")
                Row { spacing: 5; Icon { name: "stack"; anchors.verticalCenter: parent.verticalCenter; color: bar.here && Ui.open === "back" ? "#fff" : Theme.ink } Text { text: Background.list.length; color: bar.here && Ui.open === "back" ? "#fff" : Theme.ink; font { family: Theme.font; pixelSize: 13; weight: Font.DemiBold } } }
            }
            Repeater {
                model: SystemTray.items
                Pill {
                    id: tray
                    required property var modelData
                    width: 30; hint: modelData.title || modelData.id
                    onClicked: modelData.onlyMenu ? menu() : modelData.activate()
                    onMenuAsked: menu()
                    function menu() { if (modelData.hasMenu) { const p = mapToItem(null, 0, height + 6); modelData.display(bar, p.x, p.y); } }
                    IconImage { implicitSize: 18; source: tray.modelData.icon }
                }
            }
            Pill { visible: Session.layouts.length > 1; hint: "Trocar o teclado"; text: Session.layouts[Session.layout]?.tag ?? ""; onClicked: Session.nextLayout() }
            Pill {
                id: quick
                hint: `Controles rápidos. Rede: ${Net.label}. Volume: ${Math.round(Sound.volume * 100)}%`
                current: bar.here && Ui.open === "quick"
                readonly property color fg: current ? "#fff" : Theme.ink
                onClicked: bar.toggle("quick")
                onScrolled: s => Sound.set(Sound.volume + s * .05)
                Row {
                    spacing: 10
                    Icon { name: Net.icon; color: quick.fg }
                    Icon { visible: Store.data.dnd; name: "belloff"; color: quick.fg }
                    Icon { name: Sound.icon; color: quick.fg }
                    Row { visible: UPower.displayDevice?.isLaptopBattery ?? false; spacing: 5; Icon { name: "battery"; color: quick.fg } Text { anchors.verticalCenter: parent.verticalCenter; text: Math.round(UPower.displayDevice.percentage * 100) + "%"; color: quick.fg; font { family: Theme.font; pixelSize: 13; weight: Font.DemiBold } } }
                }
            }
            Pill { hint: "Desligar"; onClicked: bar.toggle("power"); Icon { name: "power" } }
        }
    }
}
