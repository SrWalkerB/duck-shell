import QtQuick
import QtQuick.Layouts

// Caixa de texto com ícone.
Rectangle {
    id: f
    property string icon
    property string placeholder
    property alias text: input.text
    property alias input: input
    property bool secret: false
    signal accepted()
    Layout.fillWidth: true
    implicitWidth: 240; implicitHeight: 46; radius: 14
    color: Theme.field; border { width: input.activeFocus ? 2 : 1; color: input.activeFocus ? Theme.accent : Theme.line }
    MouseArea { anchors.fill: parent; cursorShape: Qt.IBeamCursor; onPressed: input.forceActiveFocus() } // a caixa toda recebe o clique
    RowLayout {
        anchors { fill: parent; leftMargin: 14; rightMargin: 14 }
        spacing: 10
        Icon { visible: f.icon; name: f.icon; size: 19 }
        TextInput {
            id: input
            Layout.fillWidth: true
            clip: true; selectByMouse: true
            color: Theme.ink; selectionColor: Theme.accent; selectedTextColor: "#fff"
            echoMode: f.secret ? TextInput.Password : TextInput.Normal
            font { family: Theme.font; pixelSize: 15 }
            Keys.onReturnPressed: f.accepted(); Keys.onEnterPressed: f.accepted() // assim o Enter não chega também à janela
            Label { anchors.fill: parent; visible: !input.text; text: f.placeholder; color: Theme.dim; font.pixelSize: 15 }
        }
    }
}
