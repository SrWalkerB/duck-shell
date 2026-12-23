import QtQuick
import QtQuick.Layouts

// Um aviso, igual na lista e no canto da tela.
Rectangle {
    id: n
    required property var note
    property bool toast: false
    signal gone()
    // Avisa o app antes de tirar o aviso da tela, mas só depois de este clique terminar: os dois apagam este botão.
    function answer(a) { const out = gone; Qt.callLater(() => { a.invoke(); out(); }); }
    implicitWidth: 320; implicitHeight: col.implicitHeight + (toast ? 32 : 24)
    radius: 14; color: toast ? "transparent" : Theme.sunk
    readonly property var acts: [...(note?.actions ?? [])]
    readonly property var main: acts.find(a => a.identifier === "default") ?? null
    MouseArea { anchors.fill: parent; enabled: n.main !== null; onClicked: { Ui.close(); n.answer(n.main); } }
    ColumnLayout {
        id: col
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: n.toast ? 16 : 12 }
        spacing: 8
        RowLayout {
            spacing: 9
            Image { Layout.preferredWidth: 20; Layout.preferredHeight: 20; sourceSize: Qt.size(40, 40); source: n.note ? Notices.image(n.note) : "" }
            Label { Layout.fillWidth: true; dim: true; text: n.note ? Notices.app(n.note)?.name || n.note.appName || qsTr("Sistema") : "" }
            Label { dim: true; text: n.note ? Notices.when(n.note) : "" }
            RoundButton { implicitWidth: 26; implicitHeight: 26; icon: "x"; hint: qsTr("Dispensar"); flat: true; onClicked: n.note.dismiss() }
        }
        Label { Layout.fillWidth: true; bold: true; text: n.note?.summary ?? ""; textFormat: Text.PlainText; maximumLineCount: 2; wrapMode: Text.Wrap }
        Label { Layout.fillWidth: true; Layout.topMargin: -6; visible: text; text: (n.note?.body ?? "").replace(/<\s*img\b[^>]*>?/gi, " "); textFormat: Text.StyledText; font.pixelSize: 13; maximumLineCount: 4; wrapMode: Text.Wrap }
        RowLayout {
            visible: buttons.count > 0; spacing: 8
            Repeater { id: buttons; model: n.acts.filter(a => a.identifier !== "default").slice(0, 3); TextButton { required property var modelData; required property int index; primary: index === 0; text: modelData.text; onClicked: n.answer(modelData) } }
        }
    }
}
