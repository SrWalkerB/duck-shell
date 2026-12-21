import QtQuick
import QtQuick.Layouts
import Duck

// Teclados: quais a pessoa usa, em que ordem, e a lista para adicionar outro.
ColumnLayout {
    id: page
    property bool adding: false
    // Nomes que as pessoas usam e a lista do sistema não traz.
    readonly property var also: ({ "br/": "abnt abnt2 brasileiro cedilha", "us/": "americano", "us/intl": "americano internacional acentos", "us/alt-intl": "americano internacional acentos cedilha", "us/altgr-intl": "americano internacional acentos", "pt/": "portugal" })
    readonly property var common: ["br/", "us/", "us/intl", "us/alt-intl", "pt/"]
    readonly property var all: {
        if (!adding) return [];
        const id = k => k.code + "/" + k.variant, l = Keyboards.all().map(k => ({ id: id(k), code: k.code, variant: k.variant, name: k.name, words: plain([k.name, k.code, k.variant, also[id(k)] ?? ""].join(" ")) }));
        return [...common.map(c => l.find(k => k.id === c)).filter(k => k), ...l.filter(k => !common.includes(k.id))];
    }
    // Primeiro os nomes que começam com o que foi digitado, depois os que têm uma palavra que começa assim.
    readonly property var hits: {
        const used = Session.layouts.map(k => k.code + "/" + k.variant), q = plain(find.text).split(/\s+/).filter(w => w);
        const l = all.filter(k => !used.includes(k.id) && q.every(w => k.words.includes(w)));
        if (!q.length) return l;
        const rank = k => { const n = plain(k.name); return n.startsWith(q[0]) ? 0 : n.split(/[^a-z0-9]+/).some(w => w.startsWith(q[0])) ? 1 : 2; };
        return l.map((k, i) => [rank(k), i, k]).sort((a, b) => a[0] - b[0] || a[1] - b[1]).map(x => x[2]);
    }
    function plain(t) { return t.normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase(); }
    function add(k) { Session.setLayouts([...Session.layouts, k]); adding = false; }
    function remove(i) { Session.setLayouts(Session.layouts.filter((k, n) => n !== i)); }
    function raise(i) { const l = [...Session.layouts]; l.splice(i - 1, 0, l.splice(i, 1)[0]); Session.setLayouts(l); }
    function open() { find.text = ""; adding = true; list.positionViewAtBeginning(); find.input.forceActiveFocus(); }
    spacing: 24

    ColumnLayout {
        visible: !page.adding; Layout.fillWidth: true; spacing: 4
        Label { Layout.fillWidth: true; Layout.topMargin: -12; Layout.bottomMargin: 8; dim: true; wrapMode: Text.Wrap; text: Session.layouts.length > 1 ? "Clique em um para usar agora. O primeiro da lista é o que vale quando você entra." : "Com dois ou mais teclados, a barra ganha um botão para trocar." }
        Repeater {
            model: Session.layouts
            RowLayout {
                id: row
                required property var modelData
                required property int index
                Layout.fillWidth: true; spacing: 4
                MenuRow { icon: "keyb"; text: row.modelData.name; detail: row.modelData.tag; picked: Session.layout === row.index; mark: picked ? "check" : ""; onClicked: Session.setLayout(row.index) }
                RoundButton { visible: Session.layouts.length > 1; enabled: row.index > 0; opacity: enabled ? 1 : .3; flat: true; icon: "up"; hint: "Subir " + row.modelData.name; onClicked: page.raise(row.index) }
                RoundButton { visible: Session.layouts.length > 1; flat: true; icon: "x"; hint: "Tirar " + row.modelData.name; onClicked: page.remove(row.index) }
            }
        }
        RowLayout {
            Layout.topMargin: 10; spacing: 14
            TextButton { visible: Session.layouts.length < Session.maxLayouts; primary: true; text: "Adicionar teclado"; onClicked: page.open() }
            Label { visible: Session.layouts.length >= Session.maxLayouts; dim: true; text: "O sistema aceita até quatro teclados. Tire um para adicionar outro." }
        }
    }
    ColumnLayout {
        visible: !page.adding; Layout.fillWidth: true; spacing: 8
        Label { text: "Testar"; bold: true }
        Field { icon: "pen"; placeholder: "Escreva aqui para ver os acentos" }
    }
    RowLayout {
        visible: !page.adding && Session.layouts.length > 1; Layout.fillWidth: true; spacing: 16
        ColumnLayout { spacing: 1; Label { Layout.fillWidth: true; text: "Atalho para trocar de teclado"; font.weight: Font.Medium } Label { Layout.fillWidth: true; dim: true; text: "Fica na página Atalhos, no grupo Sistema" } }
        TextButton { text: "Ver atalhos"; onClicked: Ui.settings = "keys" }
    }

    ColumnLayout {
        visible: page.adding; Layout.fillWidth: true; spacing: 10
        RowLayout {
            spacing: 10
            Field { id: find; icon: "search"; placeholder: "Idioma, país ou modelo, como ABNT2"; onAccepted: if (page.hits.length) page.add(page.hits[0]); input.Keys.onEscapePressed: page.adding = false; onTextChanged: list.positionViewAtBeginning() }
            TextButton { text: "Cancelar"; onClicked: page.adding = false }
        }
        ListView {
            id: list
            visible: page.hits.length > 0; Layout.fillWidth: true; implicitHeight: 440; clip: true; boundsBehavior: Flickable.StopAtBounds
            model: page.hits
            delegate: MenuRow { required property var modelData; width: list.width; icon: "keyb"; text: modelData.name; detail: modelData.code.toUpperCase(); mark: "plus"; onClicked: page.add(modelData) }
        }
        Label { visible: !page.hits.length; dim: true; text: "Nenhum teclado com esse nome" }
    }
}
