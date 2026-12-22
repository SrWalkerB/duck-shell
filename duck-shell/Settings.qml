import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Io
import Quickshell.Widgets
import Duck

// Janela de Configurações. Só entra aqui o que já funciona; cada mudança vale na hora.
FloatingWindow {
    id: win
    title: "Configurações"
    implicitWidth: 980; implicitHeight: 660
    minimumSize: Qt.size(780, 480)
    color: Theme.window
    onVisibleChanged: if (!visible) Ui.settings = ""
    Connections { target: Ui; function onRaise() { const w = Windows.list.find(w => w.appId === "duck-settings"); if (w) Windows.activate(w); } }

    readonly property var page: Pages.find(Ui.settings)
    property string wanted // texto da busca
    function plain(t) { return t.normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase(); }
    readonly property var hits: { const q = plain(wanted.trim()); if (!q) return []; const ok = (n, x) => plain(n).includes(q) || plain(x ?? "").split(" ").some(w => w.startsWith(q)); return [...Pages.list.filter(p => ok(p[1])).map(p => [p[1], p[0], ""]), ...Pages.items.filter(i => ok(i[0], i[2])).map(i => [i[0], i[1], Pages.find(i[1])[1]])].slice(0, 12); }
    readonly property var pages: ({ net: netC, bt: btC, screen: screenC, sound: soundC, look: lookC, dock: dockC, desk: deskC, win: winC, keys: keysC, apps: appsC, notices: noticesC, keyboard: keyboardC, power: powerC, problems: problemsC, disks: disksC, system: systemC })

    component Section: ColumnLayout {
        id: sec
        property string title
        default property alias rows: inner.data
        Layout.fillWidth: true; spacing: 8
        Label { visible: sec.title; text: sec.title; bold: true }
        ColumnLayout { id: inner; Layout.fillWidth: true; spacing: 0 }
    }
    // Linha com nome, explicação e o controle à direita.
    component Line: ColumnLayout {
        id: ln
        property string name
        property string note
        default property alias control: slot.data
        Layout.fillWidth: true; spacing: 0
        RowLayout {
            Layout.fillWidth: true; Layout.minimumHeight: 58; spacing: 16
            ColumnLayout { spacing: 1; Label { Layout.fillWidth: true; text: ln.name; font.weight: Font.Medium } Label { Layout.fillWidth: true; visible: ln.note; dim: true; wrapMode: Text.Wrap; text: ln.note } }
            RowLayout { id: slot; Layout.fillWidth: false; Layout.alignment: Qt.AlignRight }
        }
        Rule {}
    }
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
                Accessible.name: "Buscar nas configurações"
                onTextChanged: win.wanted = text
                onAccepted: if (win.hits.length) { Ui.settings = win.hits[0][1]; text = ""; }
                Keys.onEscapePressed: text = ""
                Label { anchors.fill: parent; verticalAlignment: Text.AlignVCenter; visible: !find.text; text: "Buscar"; color: Theme.dim }
            }
        }
        Flickable {
            anchors { fill: parent; margins: 12; topMargin: 66 }
            contentHeight: win.wanted.trim() ? found.implicitHeight : menu.implicitHeight; clip: true; boundsBehavior: Flickable.StopAtBounds
            ColumnLayout {
                id: found; visible: win.wanted.trim() !== ""; width: parent.width; spacing: 2
                Repeater { model: win.hits; MenuRow { required property var modelData; icon: Pages.find(modelData[1])[2]; text: modelData[0]; detail: modelData[2]; onClicked: Ui.settings = modelData[1] } }
                Label { visible: !win.hits.length; Layout.margins: 12; dim: true; text: "Nada com esse nome" }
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
            TextButton { visible: !Store.same(head.keys); text: "Voltar ao padrão"; onClicked: Store.restore(head.keys) }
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
            Line { visible: Net.wifi !== null; name: "Rede sem fio"; Toggle { on: Net.radio; hint: "Rede sem fio"; onClicked: Net.setRadio(!on) } }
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
                    title: Displays.list.length > 1 ? `${modelData.model || "Tela"} (${modelData.name})` : modelData.model || "Tela"
                    Line { name: "Resolução"; note: "Se a imagem sumir, volta sozinha em 15 segundos"; Pick { hint: "Resolução"; options: Screens.sizes(mon.modelData); value: mon.mode ? mon.mode.width + "x" + mon.mode.height : ""; onPicked: v => Screens.setSize(mon.modelData, v) } }
                    Line { name: "Atualização"; note: "Mais alto deixa o movimento mais liso"; Pick { hint: "Atualização"; options: Screens.rates(mon.modelData); value: mon.modelData.mode; empty: mon.mode ? Screens.hz(mon.mode.hz) : ""; onPicked: v => Screens.setMode(mon.modelData, v) } }
                    Line { name: "Tamanho de tudo"; Pick { hint: "Tamanho de tudo"; options: Screens.scales(mon.modelData); value: mon.modelData.scale; onPicked: v => Screens.setScale(mon.modelData, v) } }
                }
            }
            Section {
                title: "Luz noturna"
                Line { name: "Luz noturna"; note: "Deixa a tela mais quente, para cansar menos à noite"; Toggle { on: Store.data.night; hint: "Luz noturna"; onClicked: Store.data.night = !on } }
                Line { name: "Força"; opacity: Store.data.night ? 1 : .5; enabled: Store.data.night; Slide { Layout.preferredWidth: 300; hint: "Força da luz noturna"; value: (6000 - Store.data.nightTemp) / 3500; onMoved: v => Store.data.nightTemp = Math.round((6000 - v * 3500) / 100) * 100 } }
            }
        }
    }
    Component {
        id: lookC
        Page {
            Section {
                title: "Tema"
                RowLayout {
                    spacing: 14
                    Repeater {
                        model: [[false, "Claro", "#fffdfb", "#33191c"], [true, "Escuro", "#2a1a22", "#f8ecec"]]
                        ColumnLayout {
                            id: pic
                            required property var modelData
                            readonly property bool on: Store.data.dark === modelData[0]
                            spacing: 7
                            Accessible.role: Accessible.RadioButton; Accessible.name: modelData[1]; Accessible.checked: on
                            Rectangle {
                                implicitWidth: 168; implicitHeight: 100; radius: 13; color: Theme.line; border { width: 3; color: pic.on ? Theme.accent : Theme.line }
                                Image { anchors { fill: parent; margins: 3 } source: Theme.wallpaper; sourceSize.width: 340; fillMode: Image.PreserveAspectCrop; asynchronous: true }
                                Rectangle {
                                    x: 20; y: 22; width: 128; height: 75; topLeftRadius: 8; topRightRadius: 8; color: pic.modelData[2]
                                    Rectangle { x: 10; y: 12; width: 70; height: 6; radius: 3; color: pic.modelData[3] }
                                    Rectangle { x: 10; y: 26; width: 42; height: 6; radius: 3; color: Theme.accent }
                                }
                                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Store.data.dark = pic.modelData[0] }
                            }
                            Label { Layout.alignment: Qt.AlignHCenter; text: pic.modelData[1]; bold: pic.on }
                        }
                    }
                }
            }
            Section {
                title: "Papel de parede"
                Flow {
                    Layout.fillWidth: true; spacing: 12
                    Repeater {
                        model: { const l = ["", ...Files.pictures()], w = Store.data.wallpaper; return l.includes(w) ? l : ["", w, ...l.slice(1)]; }
                        Rectangle {
                            id: wp
                            required property string modelData
                            readonly property bool on: Store.data.wallpaper === modelData
                            width: 148; height: 92; radius: 13; color: Theme.line; border { width: 3; color: on ? Theme.accent : wm.containsMouse ? Theme.hover : Theme.line }
                            Accessible.role: Accessible.RadioButton; Accessible.name: modelData ? modelData.split("/").pop() : "O que vem com o Duck Shell"; Accessible.checked: on
                            ClippingRectangle { anchors { fill: parent; margins: 3 } radius: 10; color: "transparent"; Image { anchors.fill: parent; source: wp.modelData ? "file://" + wp.modelData.split("/").map(encodeURIComponent).join("/") : "assets/wallpaper.jpg"; sourceSize: Qt.size(296, 0); fillMode: Image.PreserveAspectCrop; asynchronous: true; cache: false } }
                            MouseArea { id: wm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Store.data.wallpaper = wp.modelData }
                        }
                    }
                }
                RowLayout { Layout.topMargin: 6; spacing: 14; TextButton { text: "Escolher arquivo"; onClicked: Files.choosePicture() } Label { Layout.fillWidth: true; dim: true; text: "Aqui aparecem as fotos da sua pasta Imagens" } }
                Connections { target: Files; function onPicked(path) { Store.data.wallpaper = path; } }
            }
            Section {
                title: "Cor de destaque"
                Row {
                    spacing: 12
                    Repeater {
                        model: [["Carmim", "#a3213f"], ["Laranja", "#b4500c"], ["Ameixa", "#7b3a86"], ["Azul", "#0b679f"], ["Verde", "#2c6e49"], ["Grafite", "#4b4f58"]]
                        Rectangle {
                            required property var modelData
                            readonly property bool on: Store.data.accent === modelData[1]
                            width: 38; height: 38; radius: 19; color: modelData[1]; scale: sw.containsMouse ? 1.08 : 1
                            Behavior on scale { NumberAnimation { duration: Theme.ms(120) } }
                            Accessible.role: Accessible.RadioButton; Accessible.name: modelData[0]; Accessible.checked: on
                            Icon { visible: parent.on; anchors.centerIn: parent; name: "check"; color: "#fff"; size: 20; stroke: 2.4 }
                            MouseArea { id: sw; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Store.data.accent = parent.modelData[1] }
                        }
                    }
                }
            }
            Section {
                title: "Movimento e vidro"
                Line { visible: Theme.blur; name: "Opacidade"; note: "Menos é mais transparente"; Slide { Layout.preferredWidth: 300; hint: "Opacidade"; value: Store.data.glass; onMoved: v => Store.data.glass = Math.max(.3, Math.round(v * 100) / 100) } }
                Line { name: "Animações"; note: "Vale para as janelas e para o shell"; Segment { value: Store.data.motion; options: [[0, "Nenhuma"], [.6, "Rápidas"], [1, "Normais"], [1.6, "Lentas"]]; onPicked: v => Store.data.motion = v } }
            }
        }
    }
    Component {
        id: dockC
        Page {
            Section {
                Line { name: "Estilo"; Segment { value: Store.data.dockNames; options: [[false, "Só ícones"], [true, "Com nomes"]]; onPicked: v => Store.data.dockNames = v } }
                Line { name: "Tamanho dos ícones"; Slide { Layout.preferredWidth: 300; hint: "Tamanho dos ícones"; value: (Store.data.iconSize - 32) / 40; shown: Store.data.iconSize + " px"; onMoved: v => Store.data.iconSize = 32 + Math.round(v * 20) * 2 } }
                Line { name: "Quando mostrar"; note: "Escondida, ela volta ao encostar o mouse na borda de baixo" }
                Segment { Layout.topMargin: 12; value: Store.data.dockHide; options: [["never", "Sempre"], ["max", "Some com janela maximizada"], ["auto", "Só com o mouse embaixo"]]; onPicked: v => Store.data.dockHide = v }
            }
        }
    }
    Component {
        id: winC
        Page {
            Section {
                Line { name: "Botões"; note: "Apps já abertos mudam ao abrir de novo"; Segment { value: Store.data.buttons; options: [["icons", "Ícones"], ["dots", "Bolinhas"]]; onPicked: v => Store.data.buttons = v } }
                Line { name: "Lado dos botões"; Segment { value: Store.data.buttonSide; options: [["left", "Esquerda"], ["right", "Direita"]]; onPicked: v => Store.data.buttonSide = v } }
            }
        }
    }
    Component {
        id: deskC
        Page {
            Section {
                title: "Ícones"
                Line { name: "Mostrar os ícones"; note: "O que está na pasta Área de trabalho"; Toggle { on: Store.data.deskIcons; hint: "Mostrar os ícones"; onClicked: Store.data.deskIcons = !on } }
                Line { name: "Documentos, Downloads e Lixeira"; opacity: Store.data.deskIcons ? 1 : .5; enabled: Store.data.deskIcons; Toggle { on: Store.data.deskPlaces; hint: "Documentos, Downloads e Lixeira"; onClicked: Store.data.deskPlaces = !on } }
                Line { name: "Organizar"; opacity: Store.data.deskIcons ? 1 : .5; enabled: Store.data.deskIcons; RowLayout { spacing: 8; TextButton { text: "Por nome"; onClicked: Desktop.tidy("name") } TextButton { text: "Por tipo"; onClicked: Desktop.tidy("type") } } }
            }
            Section { title: "Áreas"; Line { name: "Quantas áreas"; note: "As janelas de uma área tirada vão para a vizinha"; Segment { value: Windows.desktops.length; options: [1, 2, 3, 4].map(n => [n, String(n)]); onPicked: v => Windows.setCount(v) } } }
        }
    }
    Component { id: keysC; KeysPage {} }
    Component {
        id: appsC
        Page {
            Section {
                Line {
                    name: "Terminal"; note: "Abre com o atalho e com o botão direito em uma pasta"
                    Pick { visible: Apps.terminals.length > 0; hint: "Terminal"; options: Apps.terminals.map(e => [e.id, e.name]); value: Apps.terminal?.id ?? ""; onPicked: v => Store.data.terminal = v }
                    TextButton { visible: !Apps.terminals.length; text: "Instalar"; onClicked: Apps.asking = true }
                }
            }
        }
    }
    Component { id: noticesC; Page { Section { Line { name: "Não perturbe"; note: "Os avisos vão direto para o calendário, sem aparecer na tela"; Toggle { on: Store.data.dnd; hint: "Não perturbe"; onClicked: Store.data.dnd = !on } } } } }
    Component { id: keyboardC; KeyboardPage {} }
    Component { id: powerC; PowerPage {} }
    Component { id: problemsC; ProblemsPage {} }
    Component {
        id: systemC
        Page {
            id: sys
            property var facts: []
            Process {
                running: true
                command: ["sh", "-c", `. /etc/os-release; echo "Sistema|$PRETTY_NAME"; echo "Nome do computador|$(uname -n)"; echo "Kernel|$(uname -r)"; echo "Janelas|KWin $(kwin_wayland --version | cut -d' ' -f2)"; echo "Processador|$(sed -n 's/^model name.*: //p' /proc/cpuinfo | head -1)"; awk '/MemTotal/ { printf "Memória|%.0f GB\\n", $2 / 1048576 }' /proc/meminfo; df -h --output=size,avail / | awk 'NR == 2 { print "Disco|" $2 " livres de " $1 }'`]
                stdout: StdioCollector { onStreamFinished: sys.facts = text.trim().split("\n").map(l => l.split("|")).filter(l => l[1]) }
            }
            Section { Line { name: "Duck Shell"; Label { dim: true; text: "em construção" } } Repeater { model: sys.facts; Line { required property var modelData; name: modelData[0]; Label { Layout.maximumWidth: 380; dim: true; text: modelData[1] } } } }
        }
    }
}
