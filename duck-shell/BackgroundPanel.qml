import QtQuick
import QtQuick.Layouts
import Quickshell

// Apps rodando sem janela: quanto usam, abrir de novo ou encerrar.
ColumnLayout {
    readonly property int wide: 388
    spacing: 10
    Component.onCompleted: Background.refresh()
    Label { text: qsTr("Apps em segundo plano"); font { pixelSize: 16; weight: Font.Bold } }
    Repeater {
        model: ScriptModel { values: Background.list; objectProp: "unit" }
        Rectangle {
            id: r
            required property var modelData
            readonly property var entry: Apps.find(modelData.app)
            Layout.fillWidth: true; implicitHeight: 60; radius: 14; color: Theme.sunk
            RowLayout {
                anchors { fill: parent; leftMargin: 12; rightMargin: 8 }
                spacing: 12
                Image { Layout.preferredWidth: 34; Layout.preferredHeight: 34; sourceSize: Qt.size(68, 68); source: Apps.icon(r.modelData.app) }
                ColumnLayout { spacing: 0; Label { Layout.fillWidth: true; bold: true; text: r.entry?.name ?? "" } Label { dim: true; text: qsTr("Sem janela, usando %1 MB").arg(r.modelData.mem) } }
                TextButton { text: qsTr("Abrir"); onClicked: { Ui.close(); Apps.launch(r.entry); } }
                RoundButton { icon: "x"; hint: qsTr("Encerrar"); flat: true; onClicked: Background.stop(r.modelData) }
            }
        }
    }
    Label { visible: !Background.list.length; dim: true; text: qsTr("Nenhum app rodando sem janela.") }
}
