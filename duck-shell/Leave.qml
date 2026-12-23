import QtQuick
import QtQuick.Layouts
import Quickshell
import Duck

// Pediram para sair ou desligar, mas algo ainda se perderia: um arquivo sem salvar ou uma cópia pela metade.
Dialog {
    id: box
    readonly property var list: Session.unsaved
    readonly property string verb: ({ logout: qsTr("Sair"), reboot: qsTr("Reiniciar"), poweroff: qsTr("Desligar") })[Session.leaving] ?? ""
    boxWidth: 460
    onDismissed: Session.leaving = ""
    ColumnLayout {
        width: parent.width; spacing: 10
        Label { Layout.fillWidth: true; wrapMode: Text.Wrap; text: box.list.length ? qsTr("Espere, ainda há algo aberto") : qsTr("Tudo terminou"); font { pixelSize: 18; weight: Font.Bold } }
        Label { Layout.fillWidth: true; wrapMode: Text.Wrap; dim: true; text: box.list.length ? qsTr("O que não foi salvo ou copiado até o fim se perde.") : qsTr("Já dá para continuar.") }
        Repeater {
            model: box.list.slice(0, 5)
            RowLayout {
                id: row
                required property var modelData
                Layout.fillWidth: true; spacing: 12
                Image { visible: !row.modelData.copy; Layout.preferredWidth: 32; Layout.preferredHeight: 32; sourceSize: Qt.size(64, 64); source: Quickshell.iconPath(Apps.find(row.modelData.app)?.icon ?? "", "application-x-executable") }
                Icon { visible: row.modelData.copy !== undefined; Layout.preferredWidth: 32; name: "copy"; size: 24 }
                ColumnLayout { spacing: 1; Label { Layout.fillWidth: true; font.weight: Font.Medium; text: row.modelData.copy ? Desktop.jobTitle(row.modelData.copy) : Apps.find(row.modelData.app)?.name ?? (row.modelData.app || qsTr("Um app")) } Label { Layout.fillWidth: true; visible: text; dim: true; text: row.modelData.copy ? Desktop.jobNote(row.modelData.copy) : row.modelData.reason } }
            }
        }
        RowLayout {
            Layout.topMargin: 12; Layout.alignment: Qt.AlignRight; spacing: 10
            TextButton { text: qsTr("Voltar"); onClicked: box.dismissed() }
            TextButton { primary: true; text: box.list.length ? qsTr("%1 mesmo assim").arg(box.verb) : box.verb; onClicked: Session.go(Session.leaving) }
        }
    }
}
