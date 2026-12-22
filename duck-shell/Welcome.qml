import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Duck

// Boas-vindas: uma janela comum, no primeiro uso. Tudo que se escolhe vale na hora; fechar ou pular também conta como visto.
FloatingWindow {
    id: win
    title: qsTr("Boas-vindas")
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
    property bool wired: true // com cabo e sem rede sem fio não há o que escolher
    readonly property var left: chosen.filter(i => !Starter.busy.includes(i) && !Starter.waiting.includes(i) && !Starter.has(Starter.find(i)))
    // Um passo só entra ou sai da lista enquanto a pessoa ainda não chegou nele.
    function look() {
        const m = Starter.missing.map(k => k.id), n = Starter.kinds.map(k => k.id).filter(i => offered.includes(i) || m.includes(i) || Starter.busy.includes(i));
        if (Starter.manager && (step < steps.indexOf(dock) || steps[step] === apps) && String(n) !== String(offered)) offered = n;
        if (step < 3) wired = !Net.available || Net.wifi === null && Net.online;
    }
    Component.onCompleted: look()
    Connections { target: Starter; function onMissingChanged() { win.look(); } function onManagerChanged() { win.look(); } }
    Connections { target: Net; function onDevicesChanged() { win.look(); } }
    readonly property var steps: [hello, lang, keys, ...(wired ? [] : [net]), looks, dock, ...(offered.length ? [apps] : []), tips]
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
            Component.onCompleted: if (Store.data.motion > 0) [...children].forEach((c, i) => rise.createObject(c, { who: c, wait: Theme.ms(90 + 70 * i) }).start())
            ColumnLayout { spacing: 4; Label { Layout.fillWidth: true; text: st.title; font { pixelSize: 24; weight: Font.Bold } } Label { Layout.fillWidth: true; dim: true; wrapMode: Text.Wrap; text: st.note; font.pixelSize: 14 } }
        }
    }

    // Cada parte entra subindo, uma logo depois da outra.
    Component {
        id: rise
        SequentialAnimation {
            id: up
            property Item who
            property int wait
            property Translate slip: Translate { y: 22 }
            Component.onCompleted: { who.opacity = 0; who.transform = [slip]; }
            PauseAnimation { duration: up.wait }
            ParallelAnimation { NumberAnimation { target: up.who; property: "opacity"; to: 1; duration: Theme.ms(300) } NumberAnimation { target: up.slip; property: "y"; to: 0; duration: Theme.ms(460); easing.type: Easing.OutCubic } }
        }
    }
    // Trocar de idioma: as palavras novas aparecem aos poucos.
    Connections { target: Lang; function onChanged() { if (Store.data.motion > 0) swap.restart(); } }
    NumberAnimation { id: swap; target: body; property: "opacity"; from: .15; to: 1; duration: Theme.ms(340); easing.type: Easing.OutCubic }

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
            TextButton { anchors { left: parent.left; leftMargin: 32; verticalCenter: parent.verticalCenter } text: qsTr("Voltar"); onClicked: win.go(-1) }
            Row {
                anchors.centerIn: parent; spacing: 7
                Accessible.role: Accessible.StaticText; Accessible.name: qsTr("Passo %1 de %2").arg(win.step).arg(win.steps.length - 1)
                Repeater { model: win.steps.length - 1; Rectangle { required property int index; readonly property bool on: index === win.step - 1; width: on ? 22 : 8; height: 8; radius: 4; color: on ? Theme.accent : Theme.rail; Behavior on width { NumberAnimation { duration: Theme.ms(260); easing.type: Easing.OutCubic } } } }
            }
            Row {
                anchors { right: parent.right; rightMargin: 32; verticalCenter: parent.verticalCenter } spacing: 10
                TextButton { visible: !win.last; text: win.buying ? qsTr("Agora não") : qsTr("Pular"); onClicked: { if (win.buying) { win.chosen = []; win.go(1); } else win.end(); } }
                TextButton { primary: true; text: win.last ? qsTr("Começar a usar") : win.buying ? (win.left.length > 1 ? qsTr("Instalar %1 apps").arg(win.left.length) : qsTr("Instalar")) : qsTr("Continuar"); onClicked: win.next() }
            }
        }
    }

    Component {
        id: hello
        Item {
            id: hi
            readonly property bool live: win.step === 0 && win.visible
            readonly property bool moving: live && Store.data.motion > 0
            // Manchas de cor passeando devagar no fundo.
            Repeater {
                model: [[.2, .2, 560, 0, 13000], [.8, .3, 480, 1, 17000], [.55, .88, 640, 2, 21000]]
                Image {
                    id: blob
                    required property var modelData
                    readonly property color tint: [Theme.accent, "#f2a65a", Qt.lighter(Theme.accent, 1.5)][modelData[3]]
                    property real t: 0
                    width: modelData[2]; height: width; sourceSize: Qt.size(128, 128); smooth: true
                    x: hi.width * (modelData[0] + .2 * Math.sin(t + modelData[3] * 2)) - width / 2; y: hi.height * (modelData[1] + .17 * Math.cos(t + modelData[3])) - height / 2; scale: 1 + .16 * Math.sin(t * 2 + modelData[3])
                    source: "data:image/svg+xml;utf8," + encodeURIComponent(`<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><defs><radialGradient id="g"><stop offset="0" stop-color="rgb(${Math.round(tint.r * 255)},${Math.round(tint.g * 255)},${Math.round(tint.b * 255)})" stop-opacity="${Theme.dark ? .5 : .38}"/><stop offset="1" stop-color="rgb(${Math.round(tint.r * 255)},${Math.round(tint.g * 255)},${Math.round(tint.b * 255)})" stop-opacity="0"/></radialGradient></defs><rect width="100" height="100" fill="url(#g)"/></svg>`)
                    NumberAnimation on t { running: hi.moving; from: 0; to: Math.PI * 2; duration: blob.modelData[4]; loops: Animation.Infinite }
                }
            }
            Column {
                anchors.centerIn: parent; spacing: 0
                // O mesmo "olá" em vários idiomas, um de cada vez, letra por letra.
                Item {
                    id: greet
                    property int turn: 0
                    readonly property var words: { const l = ["Olá", "Hello", "Hola", "Bonjour", "Ciao", "Hallo"], i = Math.max(0, ["pt", "en", "es", "fr", "it", "de"].indexOf(Lang.chosen.slice(0, 2))); return [...l.slice(i), ...l.slice(0, i)]; }
                    anchors.horizontalCenter: parent.horizontalCenter; width: letters.width; height: 150
                    Accessible.role: Accessible.StaticText; Accessible.name: words[0]
                    Row {
                        id: letters
                        Repeater {
                            model: greet.words[greet.turn % 6].split("")
                            Label {
                                id: letter
                                required property string modelData
                                required property int index
                                property real in_: Store.data.motion > 0 ? 0 : 1
                                text: modelData; opacity: Math.min(1, in_) * (1 - greet.gone); font { pixelSize: 112; weight: Font.Bold; letterSpacing: -3 }
                                transform: Translate { y: 46 * (1 - letter.in_) - 30 * greet.gone }
                                SequentialAnimation { running: Store.data.motion > 0; PauseAnimation { duration: 70 * letter.index } NumberAnimation { target: letter; property: "in_"; from: 0; to: 1; duration: 620; easing { type: Easing.OutBack; overshoot: 1.4 } } }
                            }
                        }
                    }
                    property real gone: 0
                    SequentialAnimation { running: hi.moving; loops: Animation.Infinite; PauseAnimation { duration: 2800 } NumberAnimation { target: greet; property: "gone"; to: 1; duration: 260; easing.type: Easing.InCubic } ScriptAction { script: { greet.turn++; greet.gone = 0; } } }
                }
                Label { id: line; anchors.horizontalCenter: parent.horizontalCenter; topPadding: 6; bottomPadding: 40; dim: true; text: qsTr("Vamos deixar o computador do seu jeito."); font.pixelSize: 18 }
                TextButton { id: start; anchors.horizontalCenter: parent.horizontalCenter; width: implicitWidth + 60; height: 52; radius: 16; primary: true; text: qsTr("Começar"); onClicked: win.go(1) }
            }
            Component.onCompleted: if (Store.data.motion > 0) [line, start].forEach((c, i) => rise.createObject(c, { who: c, wait: Theme.ms(420 + 140 * i) }).start())
        }
    }
    Component { id: lang; Step { title: qsTr("Escolha o seu idioma"); note: qsTr("Muda na hora."); LangPage { room: 330 } } }
    Component { id: keys; Step { title: qsTr("Teclado"); note: Session.layouts.length > 1 ? qsTr("Arraste para mudar a ordem. O primeiro é o que vale quando você entra.") : qsTr("Escreva algo para ver se os acentos saem certos."); KeyboardPage { simple: true } } }
    Component { id: net; Step { title: qsTr("Internet"); note: qsTr("Escolha a sua rede."); Line { visible: Net.wifi !== null; name: qsTr("Rede sem fio"); Toggle { on: Net.radio; hint: qsTr("Rede sem fio"); onClicked: Net.setRadio(!on) } } NetPage { Layout.fillWidth: true } } }
    Component { id: looks; Step { title: qsTr("Escolha o visual"); note: qsTr("A tela muda na hora."); ThemePick {} AccentPick {} WallPick {} } }
    Component {
        id: dock
        Step {
            title: qsTr("Dock e janelas"); note: qsTr("Cada escolha já aparece na dock e nesta janela.")
            Section {
                Line { name: "Dock"; note: qsTr("Com nomes, cada janela aberta tem o seu lugar"); Segment { value: Store.data.dockNames; options: [[false, qsTr("Só ícones")], [true, qsTr("Com nomes")]]; onPicked: v => Store.data.dockNames = v } }
                Line { name: qsTr("Botões das janelas"); note: qsTr("Minimizar, maximizar e fechar"); Segment { value: Store.data.buttons; options: [["icons", qsTr("Ícones")], ["dots", qsTr("Bolinhas")]]; onPicked: v => Store.data.buttons = v } }
                Line { name: qsTr("Lado dos botões"); Segment { value: Store.data.buttonSide; options: [["left", qsTr("Esquerda")], ["right", qsTr("Direita")]]; onPicked: v => Store.data.buttonSide = v } }
                Line { name: qsTr("Animações"); Segment { value: Store.data.motion; options: [[0, qsTr("Nenhuma")], [.6, qsTr("Rápidas")], [1, qsTr("Normais")], [1.6, qsTr("Lentas")]]; onPicked: v => Store.data.motion = v } }
            }
        }
    }
    Component {
        id: apps
        Step {
            title: qsTr("Apps que faltam"); note: qsTr("O computador ainda não tem estes. Marque só o que quiser; o sistema vai pedir a sua senha.")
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
                            Label { visible: !row.free; dim: true; text: row.done ? qsTr("Instalado") : row.later ? qsTr("Na fila") : Starter.step ? qsTr("Instalando, %1").arg(Starter.step) : qsTr("Instalando…") }
                            Rectangle { visible: row.free || row.done; implicitWidth: 24; implicitHeight: 24; radius: 8; color: row.on || row.done ? Theme.accent : "transparent"; border { width: row.on || row.done ? 0 : 2; color: Theme.dim } Icon { visible: row.on || row.done; anchors.centerIn: parent; name: "check"; size: 17; stroke: 2.4; color: "#fff" } }
                        }
                    }
                }
            }
            Label { visible: text; Layout.fillWidth: true; wrapMode: Text.Wrap; dim: !Starter.error; color: Starter.error ? (Theme.dark ? "#ff8fa0" : Theme.danger) : Theme.dim; text: Starter.error || (Starter.busy.length ? qsTr("Pode continuar ou fechar: a instalação segue sozinha.") : "") }
        }
    }
    Component {
        id: tips
        Step {
            id: tip
            title: qsTr("Quatro atalhos para começar"); note: qsTr("O resto está em Configurações, Atalhos.")
            readonly property var mine: Shortcuts.read("duck-shell")
            readonly property var kwin: Shortcuts.read("kwin")
            Section {
                Repeater {
                    model: [[qsTr("Ver todos os apps"), tip.mine.apps], [qsTr("Buscar apps, arquivos e fazer contas"), tip.mine.search], [qsTr("Trocar de janela"), tip.kwin["Walk Through Windows"]], [qsTr("Tirar um print"), tip.mine.shot]]
                    Line { id: one; required property var modelData; name: modelData[0]; Rectangle { implicitWidth: key.implicitWidth + 26; implicitHeight: 34; radius: 10; color: Theme.sunk; Label { id: key; anchors.centerIn: parent; text: one.modelData[1]?.keys?.length ? Actions.pretty(one.modelData[1].keys[0]) : qsTr("Nenhum"); font { pixelSize: 13; weight: Font.DemiBold } } } }
                }
            }
            Label { Layout.fillWidth: true; dim: true; wrapMode: Text.Wrap; text: qsTr("Tudo o que você escolheu pode mudar depois: clique com o botão direito na área de trabalho e abra as Configurações. Para ver esta janela de novo, vá em Configurações, Sistema.") }
        }
    }
}
