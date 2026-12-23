import QtQuick
import QtQuick.Layouts
import Quickshell.Bluetooth

// Aparelhos Bluetooth: usada no painel rápido e nas Configurações.
ColumnLayout {
    id: q
    readonly property var bt: Bluetooth.defaultAdapter
    spacing: 12
    // Procurar gasta bateria e pode picotar o som do fone: para quando a página some.
    function rest() { if (bt?.discovering) bt.discovering = false; }
    onVisibleChanged: if (!visible) rest()
    Component.onDestruction: rest()
    Repeater {
        model: q.bt?.enabled ? q.bt.devices : null
        MenuRow {
            required property var modelData
            icon: /head|audio/.test(modelData.icon) ? "head" : /keyboard/.test(modelData.icon) ? "keyb" : "bt"
            text: modelData.name; picked: modelData.connected; mark: picked ? "check" : ""
            detail: modelData.connected ? (modelData.batteryAvailable ? qsTr("Conectado, bateria %1").arg(Math.round(modelData.battery * 100) + "%") : qsTr("Conectado")) : modelData.paired ? qsTr("Clique para conectar") : qsTr("Clique para parear")
            onClicked: modelData.connected ? modelData.disconnect() : modelData.paired ? modelData.connect() : modelData.pair()
        }
    }
    Label { visible: !q.bt?.enabled; dim: true; text: q.bt ? qsTr("O Bluetooth está desligado.") : qsTr("Este computador não tem Bluetooth.") }
    MenuRow { visible: q.bt?.enabled ?? false; icon: "search"; text: q.bt?.discovering ? qsTr("Procurando aparelhos…") : qsTr("Procurar aparelhos"); onClicked: q.bt.discovering = !q.bt.discovering }
}
