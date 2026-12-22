import QtQuick
import QtQuick.Layouts

// Grupo de linhas com título.
ColumnLayout {
    id: sec
    property string title
    default property alias rows: inner.data
    Layout.fillWidth: true; spacing: 8
    Label { visible: sec.title; text: sec.title; bold: true }
    ColumnLayout { id: inner; Layout.fillWidth: true; spacing: 0 }
}
