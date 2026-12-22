import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets

// Discos e pendrives: o que está conectado e o que acontece ao conectar.
ColumnLayout {
    spacing: 24
    component Option: ColumnLayout {
        id: o
        property string name
        property string note
        property bool on
        signal clicked()
        Layout.fillWidth: true; spacing: 0
        RowLayout {
            Layout.fillWidth: true; Layout.minimumHeight: 58; spacing: 16
            ColumnLayout { spacing: 1; Label { Layout.fillWidth: true; text: o.name; font.weight: Font.Medium } Label { Layout.fillWidth: true; dim: true; wrapMode: Text.Wrap; text: o.note } }
            Toggle { on: o.on; hint: o.name; onClicked: o.clicked() }
        }
        Rule {}
    }
    ColumnLayout {
        Layout.fillWidth: true; spacing: 0
        Label { text: "Conectados agora"; bold: true }
        Label { visible: !Disks.list.length; Layout.topMargin: 14; dim: true; text: "Nenhum pendrive ou disco externo." }
        Repeater {
            model: Disks.list
            ColumnLayout {
                id: row
                required property var modelData
                Layout.fillWidth: true; spacing: 0
                RowLayout {
                    Layout.fillWidth: true; Layout.minimumHeight: 64; spacing: 12
                    IconImage { implicitSize: 34; source: Quickshell.iconPath(row.modelData.icon, row.modelData.plain) }
                    ColumnLayout { spacing: 1; Label { Layout.fillWidth: true; text: row.modelData.name; textFormat: Text.PlainText; font.weight: Font.Medium } Label { Layout.fillWidth: true; dim: true; text: Disks.info(row.modelData) } }
                    TextButton { visible: !row.modelData.busy; text: "Abrir"; onClicked: Disks.open(row.modelData.id) }
                    TextButton { visible: !row.modelData.busy && !Disks.out[row.modelData.id]; text: "Ejetar"; onClicked: Disks.eject(row.modelData.id) }
                }
                Rule {}
            }
        }
    }
    ColumnLayout {
        Layout.fillWidth: true; spacing: 0
        Label { text: "Ao conectar"; bold: true }
        Option { name: "Mostrar na área de trabalho"; note: "O botão direito no ícone tem Ejetar"; on: Store.data.deskDisks; onClicked: Store.data.deskDisks = !on }
        Option { name: "Abrir a pasta sozinho"; note: "Desligado, só aparece o aviso no canto"; on: Store.data.diskOpen; onClicked: Store.data.diskOpen = !on }
    }
}
