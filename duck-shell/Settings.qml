import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Io
import Duck

// Janela de Configurações. Só entra aqui o que já funciona; cada mudança vale na hora.
FloatingWindow {
    id: win
    title: qsTr("Configurações")
    implicitWidth: 980; implicitHeight: 660
    minimumSize: Qt.size(780, 480)
    color: Theme.window
    onVisibleChanged: if (!visible) Ui.settings = ""
    Connections { target: Ui; function onRaise() { const w = Windows.list.find(w => w.appId === "duck-settings"); if (w) Windows.activate(w); } }

    readonly property var page: Pages.find(Ui.settings)
    property string wanted // texto da busca
    function pick(hit) { if (!hit) return; find.text = ""; Pages.open(hit[1], hit[3]); }
    function plain(t) { return t.normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase(); }
    readonly property var hits: { const q = plain(wanted.trim()); if (!q) return []; const ok = (n, x) => plain(n).includes(q) || plain(x ?? "").split(" ").some(w => w.startsWith(q)); return [...Pages.list.filter(p => ok(p[1])).map(p => [p[1], p[0], ""]), ...Pages.items.filter(i => ok(i[0], i[2])).map(i => [i[0], i[1], Pages.find(i[1])[1], i[3]])].slice(0, 12); }
    readonly property var pages: ({ net: netC, bt: btC, screen: screenC, sound: soundC, look: lookC, dock: dockC, desk: deskC, win: winC, keys: keysC, apps: appsC, notices: noticesC, keyboard: keyboardC, lang: langC, power: powerC, problems: problemsC, disks: disksC, system: systemC })

    component Page: ColumnLayout { spacing: 24 }

    Rectangle {
        id: nav
        width: 228; height: parent.height; color: Theme.side
        Rectangle { anchors { right: parent.right; top: parent.top; bottom: parent.bottom } width: 1; color: Theme.line }
        Rectangle {
            x: 12; y: 14; width: parent.width - 24; height: 40; radius: 12; color: Theme.sunk; border { width: find.activeFocus ? 2 : 0; color: Theme.accent }
            Icon { x: 12; anchors.verticalCenter: parent.verticalCenter; name: "search"; size: 17; color: Theme.dim }
            TextInput {
                id: find
                x: 38; width: parent.width - 48; height: parent.height; verticalAlignment: TextInput.AlignVCenter; clip: true; selectByMouse: true; color: Theme.ink; selectionColor: Theme.accent; selectedTextColor: "#fff"; font { family: Theme.font; pixelSize: 14 }
                Accessible.name: qsTr("Buscar nas configurações")
                onTextChanged: win.wanted = text
                onAccepted: win.pick(win.hits[0])
                Keys.onEscapePressed: text = ""
                Label { anchors.fill: parent; verticalAlignment: Text.AlignVCenter; visible: !find.text; text: qsTr("Buscar"); color: Theme.dim }
            }
        }
        Flickable {
            anchors { fill: parent; margins: 12; topMargin: 66 }
            contentHeight: win.wanted.trim() ? found.implicitHeight : menu.implicitHeight; clip: true; boundsBehavior: Flickable.StopAtBounds
            ColumnLayout {
                id: found; visible: win.wanted.trim() !== ""; width: parent.width; spacing: 2
                Repeater { model: win.hits; MenuRow { required property var modelData; icon: Pages.find(modelData[1])[2]; text: modelData[0]; detail: modelData[2]; onClicked: win.pick(modelData) } }
                Label { visible: !win.hits.length; Layout.margins: 12; dim: true; text: qsTr("Nada com esse nome") }
            }
            ColumnLayout {
                id: menu; visible: !found.visible; width: parent.width; spacing: 2
                Repeater {
                    model: Pages.groups
                    ColumnLayout {
                        id: group
                        required property var modelData
                        required property int index
                        Layout.fillWidth: true; spacing: 2
                        Label { Layout.leftMargin: 12; Layout.topMargin: group.index ? 12 : 4; Layout.bottomMargin: 2; text: group.modelData[0]; dim: true; font { pixelSize: 12; weight: Font.DemiBold } }
                        Repeater { model: group.modelData[1]; MenuRow { required property var modelData; icon: modelData[2]; text: modelData[1]; picked: win.page[0] === modelData[0]; onClicked: Ui.settings = modelData[0] } }
                    }
                }
            }
        }
    }
    Flickable {
        id: scroll
        anchors { left: nav.right; right: parent.right; top: parent.top; bottom: parent.bottom }
        contentHeight: body.y + body.implicitHeight + 32; clip: true; boundsBehavior: Flickable.StopAtBounds
        RowLayout {
            id: head
            readonly property var keys: ({ look: ["dark", "accent", "wallpaper", "glass", "motion"], win: ["buttons", "buttonSide"], dock: ["iconSize", "dockHide", "dockNames"], desk: ["deskIcons", "deskPlaces"], disks: ["deskDisks", "diskOpen"], screen: ["night", "nightTemp"], apps: ["terminal"], power: ["blankAfter", "askPassword", "suspendAfter", "powerKey"] })[win.page[0]] ?? []
            x: 32; y: 22; width: scroll.width - 64; height: 36
            Label { Layout.fillWidth: true; text: win.page[1]; font { pixelSize: 24; weight: Font.Bold } }
            TextButton { visible: !Store.same(head.keys); text: qsTr("Voltar ao padrão"); onClicked: Store.restore(head.keys) }
        }
        Loader {
            id: body
            x: 32; y: 76; width: scroll.width - 64
            sourceComponent: win.pages[win.page[0]]
            onLoaded: { scroll.contentY = 0; enter.restart(); }
            NumberAnimation { id: enter; target: body; property: "opacity"; from: 0; to: 1; duration: Theme.ms(180) }
        }
    }

    Component {
        id: netC
        Page {
            Line { visible: Net.wifi !== null; name: qsTr("Rede sem fio"); Toggle { on: Net.radio; hint: qsTr("Rede sem fio"); onClicked: Net.setRadio(!on) } }
            NetPage { Layout.fillWidth: true }
        }
    }
    Component {
        id: btC
        Page {
            Line { visible: Bluetooth.defaultAdapter !== null; name: "Bluetooth"; Toggle { on: Bluetooth.defaultAdapter?.enabled ?? false; hint: "Bluetooth"; onClicked: Bluetooth.defaultAdapter.enabled = !on } }
            BtPage { Layout.fillWidth: true }
        }
    }
    Component { id: disksC; Page { DisksPage { Layout.fillWidth: true } } }
    Component { id: soundC; Page { SoundPage { Layout.fillWidth: true } } }
    Component {
        id: screenC
        Page {
            Repeater {
                model: Displays.list
                Section {
                    id: mon
                    required property var modelData
                    readonly property var mode: modelData.modes[modelData.mode]
                    title: Displays.list.length > 1 ? `${modelData.model || qsTr("Tela")} (${modelData.name})` : modelData.model || qsTr("Tela")
                    Line { name: qsTr("Resolução"); note: qsTr("Se a imagem sumir, volta sozinha em 15 segundos"); Pick { hint: qsTr("Resolução"); options: Screens.sizes(mon.modelData); value: mon.mode ? mon.mode.width + "x" + mon.mode.height : ""; onPicked: v => Screens.setSize(mon.modelData, v) } }
                    Line { name: qsTr("Atualização"); note: qsTr("Mais alto deixa o movimento mais liso"); Pick { hint: qsTr("Atualização"); options: Screens.rates(mon.modelData); value: mon.modelData.mode; empty: mon.mode ? Screens.hz(mon.mode.hz) : ""; onPicked: v => Screens.setMode(mon.modelData, v) } }
                    Line { name: qsTr("Tamanho de tudo"); Pick { hint: qsTr("Tamanho de tudo"); options: Screens.scales(mon.modelData); value: mon.modelData.scale; onPicked: v => Screens.setScale(mon.modelData, v) } }
                }
            }
            Section {
                title: qsTr("Luz noturna")
                Line { name: qsTr("Luz noturna"); note: qsTr("Deixa a tela mais quente, para cansar menos à noite"); Toggle { on: Store.data.night; hint: qsTr("Luz noturna"); onClicked: Store.data.night = !on } }
                Line { name: qsTr("Força"); opacity: Store.data.night ? 1 : .5; enabled: Store.data.night; Slide { Layout.preferredWidth: 300; hint: qsTr("Força da luz noturna"); value: (6000 - Store.data.nightTemp) / 3500; onMoved: v => Store.data.nightTemp = Math.round((6000 - v * 3500) / 100) * 100 } }
            }
        }
    }
    Component {
        id: lookC
        Page {
            ThemePick {}
            WallPick {}
            AccentPick {}
            Section {
                title: qsTr("Movimento e vidro")
                Line { visible: Theme.blur; name: qsTr("Opacidade"); note: qsTr("Menos é mais transparente"); Slide { Layout.preferredWidth: 300; hint: qsTr("Opacidade"); value: Store.data.glass; onMoved: v => Store.data.glass = Math.max(.3, Math.round(v * 100) / 100) } }
                Line { name: qsTr("Animações"); note: qsTr("Vale para as janelas e para o shell"); Segment { value: Store.data.motion; options: [[0, qsTr("Nenhuma")], [.6, qsTr("Rápidas")], [1, qsTr("Normais")], [1.6, qsTr("Lentas")]]; onPicked: v => Store.data.motion = v } }
            }
        }
    }
    Component {
        id: dockC
        Page {
            Section {
                Line { name: qsTr("Estilo"); Segment { value: Store.data.dockNames; options: [[false, qsTr("Só ícones")], [true, qsTr("Com nomes")]]; onPicked: v => Store.data.dockNames = v } }
                Line { name: qsTr("Tamanho dos ícones"); Slide { Layout.preferredWidth: 300; hint: qsTr("Tamanho dos ícones"); value: (Store.data.iconSize - 32) / 40; shown: Store.data.iconSize + " px"; onMoved: v => Store.data.iconSize = 32 + Math.round(v * 20) * 2 } }
                Line { name: qsTr("Quando mostrar"); note: qsTr("Escondida, ela volta ao encostar o mouse na borda de baixo") }
                Segment { Layout.topMargin: 12; value: Store.data.dockHide; options: [["never", qsTr("Sempre")], ["max", qsTr("Some com janela maximizada")], ["auto", qsTr("Só com o mouse embaixo")]]; onPicked: v => Store.data.dockHide = v }
            }
        }
    }
    Component {
        id: winC
        Page {
            Section {
                Line { name: qsTr("Botões"); note: qsTr("Apps já abertos mudam ao abrir de novo"); Segment { value: Store.data.buttons; options: [["icons", qsTr("Ícones")], ["dots", qsTr("Bolinhas")]]; onPicked: v => Store.data.buttons = v } }
                Line { name: qsTr("Lado dos botões"); Segment { value: Store.data.buttonSide; options: [["left", qsTr("Esquerda")], ["right", qsTr("Direita")]]; onPicked: v => Store.data.buttonSide = v } }
            }
        }
    }
    Component {
        id: deskC
        Page {
            Section {
                title: qsTr("Ícones")
                Line { name: qsTr("Mostrar os ícones"); note: qsTr("O que está na pasta Área de trabalho"); Toggle { on: Store.data.deskIcons; hint: qsTr("Mostrar os ícones"); onClicked: Store.data.deskIcons = !on } }
                Line { name: qsTr("Documentos, Downloads e Lixeira"); opacity: Store.data.deskIcons ? 1 : .5; enabled: Store.data.deskIcons; Toggle { on: Store.data.deskPlaces; hint: qsTr("Documentos, Downloads e Lixeira"); onClicked: Store.data.deskPlaces = !on } }
                Line { name: qsTr("Organizar"); opacity: Store.data.deskIcons ? 1 : .5; enabled: Store.data.deskIcons; RowLayout { spacing: 8; TextButton { text: qsTr("Por nome"); onClicked: Desktop.tidy("name") } TextButton { text: qsTr("Por tipo"); onClicked: Desktop.tidy("type") } } }
            }
            Section { title: qsTr("Áreas"); Line { name: qsTr("Quantas áreas"); note: qsTr("As janelas de uma área tirada vão para a vizinha"); Segment { value: Windows.desktops.length; options: [1, 2, 3, 4].map(n => [n, String(n)]); onPicked: v => Windows.setCount(v) } } }
        }
    }
    Component { id: keysC; KeysPage {} }
    Component {
        id: appsC
        Page {
            Section {
                Line {
                    name: "Terminal"; note: qsTr("Abre com o atalho e com o botão direito em uma pasta")
                    Pick { visible: Apps.terminals.length > 0; hint: "Terminal"; options: Apps.terminals.map(e => [e.id, e.name]); value: Apps.terminal?.id ?? ""; onPicked: v => Store.data.terminal = v }
                    TextButton { visible: !Apps.terminals.length; text: qsTr("Instalar"); onClicked: Apps.asking = true }
                }
            }
        }
    }
    Component { id: noticesC; Page { Section { Line { name: qsTr("Não perturbe"); note: qsTr("Os avisos vão direto para o calendário, sem aparecer na tela"); Toggle { on: Store.data.dnd; hint: qsTr("Não perturbe"); onClicked: Store.data.dnd = !on } } } } }
    Component { id: langC; LangPage {} }
    Component { id: keyboardC; KeyboardPage {} }
    Component { id: powerC; PowerPage {} }
    Component { id: problemsC; ProblemsPage {} }
    Component {
        id: systemC
        Page {
            id: sys
            property var facts: []
            readonly property var names: ({ os: qsTr("Sistema"), host: qsTr("Nome do computador"), kernel: "Kernel", kwin: qsTr("Janelas"), cpu: qsTr("Processador"), mem: qsTr("Memória"), disk: qsTr("Disco") })
            Process {
                running: true
                command: ["sh", "-c", `. /etc/os-release; echo "os|$PRETTY_NAME"; echo "host|$(uname -n)"; echo "kernel|$(uname -r)"; echo "kwin|KWin $(kwin_wayland --version | cut -d' ' -f2)"; echo "cpu|$(sed -n 's/^model name.*: //p' /proc/cpuinfo | head -1)"; awk '/MemTotal/ { printf "mem|%.0f GB\\n", $2 / 1048576 }' /proc/meminfo; df -h --output=size,avail / | awk 'NR == 2 { print "disk|" $2 "|" $1 }'`]
                stdout: StdioCollector { onStreamFinished: sys.facts = text.trim().split("\n").map(l => l.split("|")).filter(l => l[1]) }
            }
            Section { Line { name: "Duck Shell"; Label { dim: true; text: qsTr("em construção") } } Line { name: qsTr("Boas-vindas"); note: qsTr("Os primeiros passos, e os apps que faltam no computador"); TextButton { text: qsTr("Abrir"); onClicked: Ui.openWelcome() } } Repeater { model: sys.facts; Line { required property var modelData; name: sys.names[modelData[0]]; Label { Layout.maximumWidth: 380; dim: true; text: modelData[2] ? qsTr("%1 livres de %2").arg(modelData[1]).arg(modelData[2]) : modelData[1] } } } }
        }
    }
}
