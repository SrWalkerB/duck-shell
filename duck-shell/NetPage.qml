import QtQuick
import QtQuick.Layouts
import Quickshell

// Redes: usada no painel rápido e nas Configurações.
ColumnLayout {
    id: netPage
    property string asking
    spacing: 12
    onVisibleChanged: if (visible) Net.scan(); else asking = ""
    Component.onCompleted: { if (!Net.busy) Net.error = ""; if (visible) Net.scan(); }
    MenuRow { visible: Net.cable !== null; icon: "cable"; text: qsTr("Cabo"); detail: qsTr("Conectado (%1)").arg(Net.cable?.device ?? ""); picked: true; mark: "check" }
    Label { Layout.fillWidth: true; visible: !Net.wifi || !Net.radio; dim: true; wrapMode: Text.Wrap; text: !Net.available ? qsTr("O serviço de rede (NetworkManager) não está ativo.") : !Net.wifi ? qsTr("Este computador não tem rede sem fio.") : qsTr("A rede sem fio está desligada.") }
    Label { visible: Net.wifi !== null && Net.radio && !Net.list.length; dim: true; text: qsTr("Procurando redes…") }
    ListView {
        Layout.fillWidth: true; Layout.preferredHeight: Math.min(320, contentHeight)
        visible: Net.wifi !== null && Net.radio; clip: true; spacing: 3
        model: ScriptModel { values: Net.list; objectProp: "ssid" }
        delegate: MenuRow {
            required property var modelData
            width: ListView.view.width
            icon: "wifi"; text: modelData.ssid; picked: modelData.on
            detail: Net.busy === modelData.ssid ? qsTr("Conectando…") : modelData.on ? qsTr("Conectada") : modelData.locked ? qsTr("Sinal %1").arg(modelData.signal + "%") : qsTr("Aberta, sem senha")
            mark: modelData.on ? "check" : modelData.locked ? "lock" : ""
            onClicked: { if (modelData.on) Net.disconnect(); else if (modelData.locked && (!Net.known.includes(modelData.ssid) || Net.refused === modelData.ssid)) { netPage.asking = modelData.ssid; pass.text = ""; pass.input.forceActiveFocus(); } else Net.connect(modelData.ssid); }
        }
    }
    Label { bold: true; font.pixelSize: 13; visible: netPage.asking; Layout.fillWidth: true; text: qsTr("Senha de %1").arg(netPage.asking) }
    RowLayout { visible: netPage.asking; Layout.fillWidth: true; Field { id: pass; icon: "lock"; secret: true; placeholder: qsTr("Senha da rede"); onAccepted: { if (text.length >= 8) { Net.connect(netPage.asking, text); netPage.asking = ""; text = ""; } } } TextButton { text: qsTr("Conectar"); primary: true; enabled: pass.text.length >= 8; opacity: enabled ? 1 : .5; onClicked: pass.accepted() } }
    Label { visible: netPage.asking && pass.text.length > 0 && pass.text.length < 8; Layout.fillWidth: true; dim: true; wrapMode: Text.Wrap; text: qsTr("A senha tem pelo menos 8 letras ou números."); font.pixelSize: 13 }
    Label { visible: Net.error; Layout.fillWidth: true; wrapMode: Text.Wrap; text: Net.error; color: Theme.danger; font.pixelSize: 13 }
}
