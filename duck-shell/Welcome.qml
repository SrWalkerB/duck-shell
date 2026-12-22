import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Duck

// Boas-vindas: uma janela comum, no primeiro uso. Tudo que se escolhe vale na hora; fechar ou pular também conta como visto.
FloatingWindow {
    id: win
    title: "Boas-vindas"
    implicitWidth: 720; implicitHeight: 620
    minimumSize: Qt.size(620, 460)
    color: Theme.window
    onVisibleChanged: if (!visible) end()
    function end() { Store.data.welcomed = true; Ui.welcome = false; }
    Connections { target: Ui; function onRaiseWelcome() { const w = Windows.list.find(w => w.appId === "duck-welcome"); if (w) Windows.activate(w); } }

    property int step: 0
    property real pos: step
    Behavior on pos { NumberAnimation { duration: Theme.ms(320); easing.type: Easing.OutCubic } }
    // O que faltava ao abrir: o que for instalado agora continua na lista, com o sinal de pronto.
    property var offered: []
    property var chosen: []
    readonly property var left: chosen.filter(i => !Starter.busy.includes(i) && !Starter.waiting.includes(i) && !Starter.has(Starter.find(i)))
    function look() { const m = Starter.missing.map(k => k.id), n = Starter.kinds.map(k => k.id).filter(i => offered.includes(i) || m.includes(i) || Starter.busy.includes(i)); if (Starter.manager && step < 4 && String(n) !== String(offered)) offered = n; }
    Component.onCompleted: look()
    Connections { target: Starter; function onMissingChanged() { win.look(); } function onManagerChanged() { win.look(); } }
    readonly property var steps: [hello, keys, looks, dock, ...(offered.length ? [apps] : []), tips]
    readonly property bool last: step === steps.length - 1
    readonly property bool buying: steps[step] === apps && left.length > 0
    function go(d) { step = Math.max(0, Math.min(steps.length - 1, step + d)); body.forceActiveFocus(); }
    function next() { if (buying) Starter.install(left); else if (last) end(); else go(1); }

    // Título, explicação e o conteúdo, que rola se não couber.
    component Step: Flickable {
        id: st
        property string title
        property string note
        default property alias rows: col.data
        contentHeight: col.y + col.implicitHeight + 16; clip: true; boundsBehavior: Flickable.StopAtBounds
        ColumnLayout {
            id: col
            x: 32; y: 28; width: st.width - 64; spacing: 22
            ColumnLayout { spacing: 4; Label { Layout.fillWidth: true; text: st.title; font { pixelSize: 24; weight: Font.Bold } } Label { Layout.fillWidth: true; dim: true; wrapMode: Text.Wrap; text: st.note; font.pixelSize: 14 } }
        }
    }

    FocusScope {
        id: body
        anchors.fill: parent; focus: true
        Keys.onReturnPressed: win.next(); Keys.onEnterPressed: win.next()
        Item {
            id: view
            anchors { left: parent.left; right: parent.right; top: parent.top; bottom: foot.top }
            clip: true
            Repeater {
                model: win.steps.length
                Loader {
                    required property int index
                    readonly property real away: index - win.pos
                    active: Math.abs(away) < 1; enabled: index === win.step
                    x: away * view.width; width: view.width; height: view.height; opacity: 1 - Math.abs(away)
                    sourceComponent: win.steps[index]
                }
            }
        }
        Item {
            id: foot
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
            height: win.step ? 72 : 0; visible: win.step > 0
            Rectangle { width: parent.width; height: 1; color: Theme.line }
            TextButton { anchors { left: parent.left; leftMargin: 32; verticalCenter: parent.verticalCenter } text: "Voltar"; onClicked: win.go(-1) }
            Row {
                anchors.centerIn: parent; spacing: 7
                Accessible.role: Accessible.StaticText; Accessible.name: `Passo ${win.step} de ${win.steps.length - 1}`
                Repeater { model: win.steps.length - 1; Rectangle { required property int index; readonly property bool on: index === win.step - 1; width: on ? 22 : 8; height: 8; radius: 4; color: on ? Theme.accent : Theme.rail; Behavior on width { NumberAnimation { duration: Theme.ms(260); easing.type: Easing.OutCubic } } } }
            }
            Row {
                anchors { right: parent.right; rightMargin: 32; verticalCenter: parent.verticalCenter } spacing: 10
                TextButton { visible: !win.last; text: win.buying ? "Agora não" : "Pular"; onClicked: { if (win.buying) { win.chosen = []; win.go(1); } else win.end(); } }
                TextButton { primary: true; text: win.last ? "Começar a usar" : win.buying ? (win.left.length > 1 ? `Instalar ${win.left.length} apps` : "Instalar") : "Continuar"; onClicked: win.next() }
            }
        }
    }

    Component {
        id: hello
        Item {
            Column {
                anchors.centerIn: parent; spacing: 0
                Rectangle { anchors.horizontalCenter: parent.horizontalCenter; width: 84; height: 84; radius: 24; color: Theme.accent; Icon { anchors.centerIn: parent; name: "grid"; size: 40; stroke: 1.8; color: "#fff" } }
                Label { anchors.horizontalCenter: parent.horizontalCenter; topPadding: 26; text: "Bem-vindo"; font { pixelSize: 46; weight: Font.Bold; letterSpacing: -.9 } }
                Label { anchors.horizontalCenter: parent.horizontalCenter; topPadding: 6; bottomPadding: 34; dim: true; text: "Vamos deixar o computador do seu jeito."; font.pixelSize: 17 }
                TextButton { anchors.horizontalCenter: parent.horizontalCenter; width: implicitWidth + 44; height: 50; primary: true; text: "Começar"; onClicked: win.go(1) }
            }
        }
    }
    Component { id: keys; Step { title: "Teclado e internet"; note: "Se já estiver certo, é só seguir."; KeyboardPage {} Section { title: "Internet"; NetPage { Layout.fillWidth: true } } } }
    Component { id: looks; Step { title: "Escolha o visual"; note: "A tela muda na hora."; ThemePick {} AccentPick {} WallPick {} } }
    Component {
        id: dock
        Step {
            title: "Dock e janelas"; note: "Cada escolha já aparece na dock e nesta janela."
            Section {
                Line { name: "Dock"; note: "Com nomes, cada janela aberta tem o seu lugar"; Segment { value: Store.data.dockNames; options: [[false, "Só ícones"], [true, "Com nomes"]]; onPicked: v => Store.data.dockNames = v } }
                Line { name: "Botões das janelas"; note: "Minimizar, maximizar e fechar"; Segment { value: Store.data.buttons; options: [["icons", "Ícones"], ["dots", "Bolinhas"]]; onPicked: v => Store.data.buttons = v } }
                Line { name: "Lado dos botões"; Segment { value: Store.data.buttonSide; options: [["left", "Esquerda"], ["right", "Direita"]]; onPicked: v => Store.data.buttonSide = v } }
                Line { name: "Animações"; Segment { value: Store.data.motion; options: [[0, "Nenhuma"], [.6, "Rápidas"], [1, "Normais"], [1.6, "Lentas"]]; onPicked: v => Store.data.motion = v } }
            }
        }
    }
    Component {
        id: apps
        Step {
            title: "Apps que faltam"; note: "O computador ainda não tem estes. Marque só o que quiser; o sistema vai pedir a sua senha."
            ColumnLayout {
                Layout.fillWidth: true; spacing: 6
                Repeater {
                    model: win.offered
                    Rectangle {
                        id: row
                        required property string modelData
                        readonly property var kind: Starter.find(modelData)
                        readonly property bool done: Starter.has(kind)
                        readonly property bool busy: Starter.busy.includes(modelData)
                        readonly property bool later: Starter.waiting.includes(modelData)
                        readonly property bool on: win.chosen.includes(modelData)
                        readonly property bool free: !done && !busy && !later
                        Layout.fillWidth: true; implicitHeight: 60; radius: 14
                        color: free && m.containsMouse ? Theme.hover : Theme.sunk; border { width: free && on ? 2 : 0; color: Theme.accent }
                        Accessible.role: Accessible.CheckBox; Accessible.name: kind.name + ": " + kind.app; Accessible.checked: on || done
                        MouseArea { id: m; anchors.fill: parent; enabled: row.free; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: win.chosen = row.on ? win.chosen.filter(i => i !== row.modelData) : [...win.chosen, row.modelData] }
                        RowLayout {
                            anchors { fill: parent; leftMargin: 14; rightMargin: 16 } spacing: 14
                            IconImage { implicitSize: 36; source: Quickshell.iconPath(row.kind.icon, "application-x-executable") }
                            ColumnLayout { spacing: 1; Label { Layout.fillWidth: true; text: row.kind.name; font.weight: Font.DemiBold } Label { Layout.fillWidth: true; dim: true; text: row.kind.app } }
                            Label { visible: !row.free; dim: true; text: row.done ? "Instalado" : row.later ? "Na fila" : "Instalando" + (Starter.step ? ", " + Starter.step : "…") }
                            Rectangle { visible: row.free || row.done; implicitWidth: 24; implicitHeight: 24; radius: 8; color: row.on || row.done ? Theme.accent : "transparent"; border { width: row.on || row.done ? 0 : 2; color: Theme.dim } Icon { visible: row.on || row.done; anchors.centerIn: parent; name: "check"; size: 17; stroke: 2.4; color: "#fff" } }
                        }
                    }
                }
            }
            Label { visible: text; Layout.fillWidth: true; wrapMode: Text.Wrap; dim: !Starter.error; color: Starter.error ? (Theme.dark ? "#ff8fa0" : Theme.danger) : Theme.dim; text: Starter.error || (Starter.busy.length ? "Pode continuar ou fechar: a instalação segue sozinha." : "") }
        }
    }
    Component {
        id: tips
        Step {
            id: tip
            title: "Quatro atalhos para começar"; note: "O resto está em Configurações, Atalhos."
            readonly property var mine: Shortcuts.read("duck-shell")
            readonly property var kwin: Shortcuts.read("kwin")
            Section {
                Repeater {
                    model: [["Ver todos os apps", tip.mine.apps], ["Buscar apps, arquivos e fazer contas", tip.mine.search], ["Trocar de janela", tip.kwin["Walk Through Windows"]], ["Tirar um print", tip.mine.shot]]
                    Line { id: one; required property var modelData; name: modelData[0]; Rectangle { implicitWidth: key.implicitWidth + 26; implicitHeight: 34; radius: 10; color: Theme.sunk; Label { id: key; anchors.centerIn: parent; text: one.modelData[1]?.keys?.length ? Actions.pretty(one.modelData[1].keys[0]) : "Nenhum"; font { pixelSize: 13; weight: Font.DemiBold } } } }
                }
            }
            Label { Layout.fillWidth: true; dim: true; wrapMode: Text.Wrap; text: "Tudo o que você escolheu pode mudar depois: clique com o botão direito na área de trabalho e abra as Configurações. Para ver esta janela de novo, vá em Configurações, Sistema." }
        }
    }
}
