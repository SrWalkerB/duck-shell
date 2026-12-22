import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import Duck

// Papel de parede: o do shell, as fotos da pasta Imagens ou um arquivo.
Section {
    title: qsTr("Papel de parede")
    Flow {
        Layout.fillWidth: true; spacing: 12
        Repeater {
            model: { const l = ["", ...Files.pictures()], w = Store.data.wallpaper; return l.includes(w) ? l : ["", w, ...l.slice(1)]; }
            Rectangle {
                id: wp
                required property string modelData
                readonly property bool on: Store.data.wallpaper === modelData
                width: 148; height: 92; radius: 13; color: Theme.line; border { width: 3; color: on ? Theme.accent : wm.containsMouse ? Theme.hover : Theme.line }
                Accessible.role: Accessible.RadioButton; Accessible.name: modelData ? modelData.split("/").pop() : qsTr("O que vem com o Duck Shell"); Accessible.checked: on
                ClippingRectangle { anchors { fill: parent; margins: 3 } radius: 10; color: "transparent"; Image { anchors.fill: parent; source: wp.modelData ? "file://" + wp.modelData.split("/").map(encodeURIComponent).join("/") : "assets/wallpaper.jpg"; sourceSize: Qt.size(296, 0); fillMode: Image.PreserveAspectCrop; asynchronous: true; cache: false } }
                MouseArea { id: wm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Store.data.wallpaper = wp.modelData }
            }
        }
    }
    RowLayout { Layout.topMargin: 6; spacing: 14; TextButton { text: qsTr("Escolher arquivo"); onClicked: Files.choosePicture() } Label { Layout.fillWidth: true; dim: true; text: qsTr("Aqui aparecem as fotos da sua pasta Imagens") } }
    Connections { target: Files; function onPicked(path) { Store.data.wallpaper = path; } }
}
