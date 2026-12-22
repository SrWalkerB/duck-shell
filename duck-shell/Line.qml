import QtQuick
import QtQuick.Layouts

// Linha com nome, explicação e o controle à direita.
ColumnLayout {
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
