import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import Duck

// Energia: apagar a tela, suspender, senha ao voltar e o botão de ligar.
ColumnLayout {
    id: page
    property bool canLock: true
    readonly property var actions: [["ask", "Perguntar"], ["suspend", "Suspender"], ["off", "Desligar"], ["none", "Nada"]]
    function times(list, now) { const l = list.includes(now) ? list : [...list, now].sort((a, b) => a - b); return [...l.map(m => [m, m < 1 ? Math.round(m * 60) + " segundos" : m === 1 ? "1 minuto" : m < 60 ? m + " minutos" : m === 60 ? "1 hora" : Math.round(m / 6) / 10 + " horas"]).filter(o => o[0] > 0), [0, "Nunca"]]; }
    spacing: 24
    Process { running: true; command: ["sh", "-c", "[ -e /etc/pam.d/kde ] || [ -e /usr/lib/pam.d/kde ]"]; onExited: code => page.canLock = code === 0 }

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
    ColumnLayout {
        Layout.fillWidth: true; spacing: 0
        Label { text: "Quando ninguém mexe no computador"; bold: true }
        Line { name: "Apagar a tela"; note: "Vídeos e chamadas mantêm a tela ligada"; Pick { hint: "Apagar a tela"; options: page.times([1, 2, 5, 10, 15, 30, 60], Store.data.blankAfter); value: Store.data.blankAfter; onPicked: v => Store.data.blankAfter = v } }
        Line { name: "Pedir a senha ao voltar"; note: page.canLock ? "Vale quando a tela apaga e quando o computador suspende" : "Falta rodar duck-shell/install-system.sh uma vez"; enabled: page.canLock; opacity: enabled ? 1 : .5; Toggle { on: page.canLock && Store.data.askPassword; hint: "Pedir a senha ao voltar"; onClicked: Store.data.askPassword = !on } }
        Line { name: "Suspender"; note: "Os apps continuam abertos, mas downloads e máquinas virtuais param"; Pick { hint: "Suspender"; options: page.times([15, 30, 60, 120, 240], Store.data.suspendAfter); value: Store.data.suspendAfter; onPicked: v => Store.data.suspendAfter = v } }
    }
    ColumnLayout {
        Layout.fillWidth: true; spacing: 0
        Label { text: "Botão de ligar do computador"; bold: true }
        Line { name: "Ao apertar"; note: "Segurar por alguns segundos sempre desliga à força"; Segment { value: Store.data.powerKey; options: page.actions; onPicked: v => Store.data.powerKey = v } }
    }
    ColumnLayout {
        visible: Power.holders.length > 0; Layout.fillWidth: true; spacing: 0
        Label { text: "Mantendo o computador acordado agora"; bold: true }
        Repeater { model: Power.holders; Line { required property var modelData; name: Apps.find(modelData.app)?.name ?? (modelData.app || "Um app"); note: modelData.reason; Label { dim: true; text: modelData.screen ? "Tela ligada" : "Só não suspende" } } }
    }
}
