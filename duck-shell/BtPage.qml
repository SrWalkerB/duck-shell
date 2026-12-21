import QtQuick
import QtQuick.Layouts
import Quickshell.Bluetooth

// Aparelhos Bluetooth: usada no painel rápido e nas Configurações.
ColumnLayout {
    id: q
    readonly property var bt: Bluetooth.defaultAdapter
    spacing: 12
    Repeater {
        model: q.bt?.enabled ? q.bt.devices : null
        MenuRow {
            required property var modelData
            icon: /head|audio/.test(modelData.icon) ? "head" : /keyboard/.test(modelData.icon) ? "keyb" : "bt"
            text: modelData.name; picked: modelData.connected; mark: picked ? "check" : ""
            detail: modelData.connected ? "Conectado" + (modelData.batteryAvailable ? `, bateria ${Math.round(modelData.battery * 100)}%` : "") : modelData.paired ? "Clique para conectar" : "Clique para parear"
            onClicked: modelData.connected ? modelData.disconnect() : modelData.paired ? modelData.connect() : modelData.pair()
        }
    }
    Label { visible: !q.bt?.enabled; dim: true; text: q.bt ? "O Bluetooth está desligado." : "Este computador não tem Bluetooth." }
    MenuRow { visible: q.bt?.enabled ?? false; icon: "search"; text: q.bt?.discovering ? "Procurando aparelhos…" : "Procurar aparelhos"; onClicked: q.bt.discovering = !q.bt.discovering }
}
