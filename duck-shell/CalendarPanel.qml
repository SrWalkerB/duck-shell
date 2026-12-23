import QtQuick
import QtQuick.Layouts
import Quickshell
import Duck

// Avisos à esquerda, mês à direita.
RowLayout {
    id: p
    readonly property int wide: 672
    spacing: 22
    property date month: new Date(today.getFullYear(), today.getMonth(), 1)
    readonly property date today: clock.date
    readonly property var pt: Qt.locale(Lang.locale)
    SystemClock { id: clock; precision: SystemClock.Hours }
    function go(d) { month = new Date(month.getFullYear(), month.getMonth() + d, 1); slip.x = d * 30; slip.opacity = 0; back.restart(); }
    Component.onCompleted: { Notices.toasts.forEach(Notices.hide); Notices.unread = false; Notices.now = new Date(); }

    ColumnLayout {
        Layout.preferredWidth: 350; Layout.fillWidth: true; Layout.alignment: Qt.AlignTop; spacing: 10
        RowLayout { Label { Layout.fillWidth: true; text: qsTr("Avisos"); font { pixelSize: 16; weight: Font.Bold } } TextButton { visible: Notices.list.length > 0; text: qsTr("Limpar tudo"); onClicked: Notices.clear() } Item { visible: !Notices.list.length; implicitHeight: 34 } }
        ListView {
            Layout.fillWidth: true; Layout.preferredHeight: Math.min(440, contentHeight); visible: count > 0
            clip: true; spacing: 10; boundsBehavior: Flickable.StopAtBounds
            model: ScriptModel { values: Notices.list; objectProp: "id" }
            delegate: Notice { required property var modelData; width: ListView.view.width; note: modelData; onGone: Ui.close() }
            remove: Transition { NumberAnimation { properties: "x"; to: 60; duration: Theme.ms(180) } NumberAnimation { property: "opacity"; to: 0; duration: Theme.ms(180) } }
            displaced: Transition { NumberAnimation { properties: "y"; duration: Theme.ms(180); easing.type: Easing.OutCubic } }
        }
        Label { visible: !Notices.list.length; Layout.fillWidth: true; Layout.topMargin: 90; horizontalAlignment: Text.AlignHCenter; dim: true; text: Store.data.dnd ? qsTr("Nenhum aviso. Não perturbe está ligado.") : qsTr("Nenhum aviso novo.") }
    }
    ColumnLayout {
        Layout.preferredWidth: 300; Layout.maximumWidth: 300; Layout.alignment: Qt.AlignTop; spacing: 10
        RowLayout {
            spacing: 4
            Label { Layout.fillWidth: true; text: (m => m.charAt(0).toUpperCase() + m.slice(1))(p.pt.toString(p.month, qsTr("MMMM 'de' yyyy"))); font { pixelSize: 16; weight: Font.Bold } }
            RoundButton { icon: "back"; hint: qsTr("Mês anterior"); flat: true; onClicked: p.go(-1) }
            RoundButton { icon: "fwd"; hint: qsTr("Próximo mês"); flat: true; onClicked: p.go(1) }
        }
        Item {
            Layout.fillWidth: true; implicitHeight: 26 + 6 * 38
            Grid {
                id: slip
                columns: 7; rowSpacing: 2
                width: parent.width
                Repeater { model: 7; Label { required property int index; width: slip.width / 7; height: 26; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter; dim: true; font.pixelSize: 12; text: p.pt.dayName(index, Locale.ShortFormat).replace(".", "") } }
                Repeater { model: p.month.getDay(); Item { width: slip.width / 7; height: 36 } }
                Repeater {
                    model: new Date(p.month.getFullYear(), p.month.getMonth() + 1, 0).getDate()
                    Item {
                        id: day
                        required property int index
                        readonly property bool isToday: index + 1 === p.today.getDate() && p.month.getMonth() === p.today.getMonth() && p.month.getFullYear() === p.today.getFullYear()
                        width: slip.width / 7; height: 36
                        Rectangle { visible: day.isToday; anchors.centerIn: parent; width: 36; height: 36; radius: 18; color: Theme.accent }
                        Label { anchors.centerIn: parent; text: day.index + 1; bold: day.isToday; color: day.isToday ? "#fff" : Theme.ink }
                    }
                }
                ParallelAnimation { id: back; NumberAnimation { target: slip; property: "x"; to: 0; duration: Theme.ms(200); easing.type: Easing.OutCubic } NumberAnimation { target: slip; property: "opacity"; to: 1; duration: Theme.ms(200) } }
            }
        }
    }
}
