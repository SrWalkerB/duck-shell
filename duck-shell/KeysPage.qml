import QtQuick
import QtQuick.Layouts
import Duck

// Atalhos: clicar, apertar as teclas novas e pronto. Se já tiverem dono, a pessoa decide.
ColumnLayout {
    id: page
    spacing: 24
    property var now: ({})          // componente → ações com as teclas de agora
    property string taking          // "componente|ação" esperando as teclas
    property var clash: null        // { name, key, text }
    readonly property string mine: "duck-shell"
    readonly property var groups: [
        ["Duck Shell", Object.keys(Actions.all).filter(id => !["showDesk", "lock", "powerKey"].includes(id)).map(id => [mine, id, Actions.all[id][0]])],
        [qsTr("Janelas"), [["kwin", "Walk Through Windows", qsTr("Trocar de janela")], ["kwin", "Walk Through Windows of Current Application", qsTr("Trocar entre janelas do mesmo app")], ["kwin", "Window Close", qsTr("Fechar a janela")], ["kwin", "Window Minimize", qsTr("Minimizar")], ["kwin", "Window Maximize", qsTr("Maximizar")], ["kwin", "Window Fullscreen", qsTr("Tela cheia")], ["kwin", "Window Quick Tile Left", qsTr("Encaixar na metade esquerda")], ["kwin", "Window Quick Tile Right", qsTr("Encaixar na metade direita")], ["kwin", "Show Desktop", qsTr("Mostrar a área de trabalho")]]],
        [qsTr("Áreas de trabalho"), [["kwin", "Switch One Desktop to the Left", qsTr("Ir para a área da esquerda")], ["kwin", "Switch One Desktop to the Right", qsTr("Ir para a área da direita")], ...[1, 2, 3, 4].map(n => ["kwin", "Switch to Desktop " + n, qsTr("Ir para a área %1").arg(n)]), ["kwin", "Window One Desktop to the Left", qsTr("Levar a janela para a esquerda")], ["kwin", "Window One Desktop to the Right", qsTr("Levar a janela para a direita")]]],
        [qsTr("Sistema"), [["ksmserver", "Lock Session", qsTr("Bloquear a tela")], ["KDE Keyboard Layout Switcher", "Switch to Next Keyboard Layout", qsTr("Trocar o teclado")]]],
        [qsTr("Seus atalhos"), Store.data.appKeys.map(id => [mine, "app:" + id, qsTr("Abrir %1").arg(Apps.find(id)?.name ?? id)])]]
    function load() { const n = {}; for (const c of ["duck-shell", "kwin", "ksmserver", "KDE Keyboard Layout Switcher"]) n[c] = Shortcuts.read(c); now = n; }
    function info(l) { return now[l[0]]?.[l[1]] ?? { keys: [], standard: [] }; }
    function label(id) { for (const g of groups) for (const l of g[1]) if (l[0] + "|" + l[1] === id) return l[2]; return ""; }
    function take(id) { taking = id; clash = null; Shortcuts.listen(true); grabber.forceActiveFocus(); }
    function stop() { if (taking) Shortcuts.listen(false); taking = ""; clash = null; load(); }
    function give(id, keys) { const [c, a] = id.split("|"); Shortcuts.set(c, a, keys); stop(); }
    function answer(key) {
        if (!taking || !key) return;
        const o = Shortcuts.owner(key), id = o.component ? o.component + "|" + o.action : "";
        if (id && id !== taking) clash = { key, id, text: qsTr("%1 já é de \"%2\".").arg(Actions.pretty(key)).arg(label(id) || o.name), keys: o.keys }; else give(taking, [key]);
    }
    Component.onCompleted: load()
    Component.onDestruction: if (taking) Shortcuts.listen(false)
    Item {
        id: grabber
        implicitHeight: 0; visible: true
        onActiveFocusChanged: if (!activeFocus && page.taking) page.stop()
        Keys.onPressed: e => { e.accepted = true; if (!page.taking) return; if (!e.modifiers && e.key === Qt.Key_Escape) return page.stop(); if (!e.modifiers && e.key === Qt.Key_Backspace) return page.give(page.taking, []); page.answer(Shortcuts.text(e.key, e.modifiers)); }
        Keys.onReleased: e => { e.accepted = true; if ((e.key === Qt.Key_Meta || e.key === Qt.Key_Super_L) && page.taking && !page.clash) page.answer("Meta"); }
    }
    Label { Layout.fillWidth: true; Layout.topMargin: -12; Layout.bottomMargin: -8; dim: true; wrapMode: Text.Wrap; text: qsTr("Clique em um atalho e aperte as teclas novas. Backspace tira o atalho e Esc cancela.") }
    Repeater {
        model: page.groups
        ColumnLayout {
            id: group
            required property var modelData
            visible: modelData[1].length > 0; Layout.fillWidth: true; spacing: 0
            Label { Layout.bottomMargin: 6; text: group.modelData[0]; bold: true }
            Repeater {
                model: group.modelData[1]
                ColumnLayout {
                    id: line
                    required property var modelData
                    readonly property string key: modelData[0] + "|" + modelData[1]
                    readonly property var it: page.info(modelData)
                    readonly property bool on: page.taking === key
                    Layout.fillWidth: true; spacing: 0
                    RowLayout {
                        Layout.fillWidth: true; Layout.minimumHeight: 50; spacing: 8
                        Label { Layout.fillWidth: true; text: line.modelData[2]; font.weight: Font.Medium }
                        RoundButton { visible: !line.on && String(line.it.keys) !== String(line.it.standard); flat: true; icon: "reload"; hint: qsTr("Voltar ao padrão"); onClicked: page.give(line.key, line.it.standard) }
                        Rectangle {
                            implicitWidth: Math.max(92, k.implicitWidth + 26); implicitHeight: 34; radius: 10; color: line.on ? Theme.accent : km.containsMouse ? Theme.hover : Theme.sunk
                            Accessible.role: Accessible.Button; Accessible.name: qsTr("Mudar o atalho: %1").arg(line.modelData[2])
                            Label { id: k; anchors.centerIn: parent; text: line.on ? qsTr("Aperte as teclas") : line.it.keys.length ? line.it.keys.map(Actions.pretty).join("  " + qsTr("ou") + "  ") : qsTr("Nenhum"); color: line.on ? "#fff" : line.it.keys.length ? Theme.ink : Theme.dim; font { pixelSize: 13; weight: Font.DemiBold } }
                            MouseArea { id: km; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: line.on ? page.stop() : page.take(line.key) }
                        }
                        RoundButton { visible: line.modelData[1].startsWith("app:"); flat: true; icon: "x"; hint: qsTr("Tirar este atalho"); onClicked: { Shortcuts.remove(line.modelData[1]); Store.data.appKeys = Store.data.appKeys.filter(i => "app:" + i !== line.modelData[1]); } }
                    }
                    RowLayout {
                        visible: line.on && page.clash !== null; Layout.bottomMargin: 10; spacing: 10
                        Label { Layout.fillWidth: true; text: page.clash?.text ?? ""; wrapMode: Text.Wrap; color: Theme.dark ? "#ff8fa0" : Theme.danger }
                        TextButton { text: qsTr("Cancelar"); onClicked: page.stop() }
                        TextButton { primary: true; text: qsTr("Usar aqui"); onClicked: { const c = page.clash, [comp, act] = c.id.split("|"), id = page.taking; Shortcuts.set(comp, act, c.keys.filter(x => x !== c.key)); page.give(id, [c.key]); } }
                    }
                    Rule {}
                }
            }
        }
    }
    RowLayout {
        Layout.fillWidth: true; spacing: 16
        ColumnLayout { spacing: 1; Label { Layout.fillWidth: true; text: qsTr("Atalho para abrir um app"); font.weight: Font.Medium } Label { Layout.fillWidth: true; dim: true; text: qsTr("Escolha o app e depois as teclas") } }
        Pick { hint: "App"; empty: qsTr("Escolher app"); options: Apps.visible.filter(e => !Store.data.appKeys.includes(e.id)).map(e => [e.id, e.name]); onPicked: id => { Store.data.appKeys = [...Store.data.appKeys, id]; Qt.callLater(() => { page.load(); page.take("duck-shell|app:" + id); }); } }
    }
}
