import QtQuick
import QtQuick.Layouts
import Quickshell

// Redes: usada no painel rápido e nas Configurações.
ColumnLayout {
    id: netPage
    property string asking
    spacing: 12
    onVisibleChanged: if (visible) Net.scan(); else asking = ""
    Component.onCompleted: if (visible) Net.scan()
    MenuRow { visible: Net.cable !== null; icon: "cable"; text: "Cabo"; detail: `Conectado (${Net.cable?.device ?? ""})`; picked: true; mark: "check" }
    Label { Layout.fillWidth: true; visible: !Net.wifi || !Net.radio; dim: true; wrapMode: Text.Wrap; text: !Net.available ? "O serviço de rede (NetworkManager) não está ativo." : !Net.wifi ? "Este computador não tem rede sem fio." : "A rede sem fio está desligada." }
    Label { visible: Net.wifi !== null && Net.radio && !Net.list.length; dim: true; text: "Procurando redes…" }
    ListView {
        Layout.fillWidth: true; Layout.preferredHeight: Math.min(320, contentHeight)
        visible: Net.wifi !== null && Net.radio; clip: true; spacing: 3
        model: ScriptModel { values: Net.list; objectProp: "ssid" }
        delegate: MenuRow {
            required property var modelData
            width: ListView.view.width
            icon: "wifi"; text: modelData.ssid; picked: modelData.on
            detail: Net.busy === modelData.ssid ? "Conectando…" : modelData.on ? "Conectada" : modelData.locked ? `Sinal ${modelData.signal}%` : "Aberta, sem senha"
            mark: modelData.on ? "check" : modelData.locked ? "lock" : ""
            onClicked: { if (modelData.on) Net.disconnect(); else if (modelData.locked && (!Net.known.includes(modelData.ssid) || Net.refused === modelData.ssid)) { netPage.asking = modelData.ssid; pass.text = ""; pass.input.forceActiveFocus(); } else Net.connect(modelData.ssid); }
        }
    }
    Label { bold: true; font.pixelSize: 13; visible: netPage.asking; Layout.fillWidth: true; text: `Senha de ${netPage.asking}` }
    RowLayout { visible: netPage.asking; Layout.fillWidth: true; Field { id: pass; icon: "lock"; secret: true; placeholder: "Senha da rede"; onAccepted: { if (text.length >= 8) { Net.connect(netPage.asking, text); netPage.asking = ""; text = ""; } } } TextButton { text: "Conectar"; primary: true; onClicked: pass.accepted() } }
    Label { visible: Net.error; Layout.fillWidth: true; wrapMode: Text.Wrap; text: Net.error; color: Theme.danger; font.pixelSize: 13 }
}
