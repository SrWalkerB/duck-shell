import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Services.Mpris

// Controles rápidos: rede, Bluetooth, som, avisos, luz noturna, tema e música.
ColumnLayout {
    id: q
    readonly property int wide: 340
    spacing: 12
    readonly property var bt: Bluetooth.defaultAdapter
    readonly property var player: Mpris.players.values.find(p => p.isPlaying) ?? Mpris.players.values[0] ?? null

    component Header: RowLayout {
        id: hd
        property string title
        default property alias extra: slot.data
        Layout.fillWidth: true; spacing: 10
        RoundButton { icon: "back"; hint: qsTr("Voltar"); onClicked: Ui.page = "" }
        Label { Layout.fillWidth: true; text: hd.title; font { pixelSize: 16; weight: Font.Bold } }
        RowLayout { id: slot }
    }
    component Slip: ColumnLayout {
        id: slip
        property string at
        Layout.fillWidth: true
        visible: Ui.page === at
        opacity: visible ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.ms(180) } }
        spacing: 12
    }

    Slip {
        at: ""
        GridLayout {
            columns: 2; columnSpacing: 8; rowSpacing: 8; Layout.fillWidth: true
            Tile { icon: Net.icon; title: qsTr("Rede"); detail: Net.label; on: Net.online; more: true; onClicked: Net.wifi && !Net.cable ? Net.setRadio(!Net.radio) : opened(); onOpened: Ui.page = "net" }
            Tile { icon: "bt"; title: "Bluetooth"; detail: !q.bt ? qsTr("Sem adaptador") : !q.bt.enabled ? qsTr("Desligado") : (n => n ? (n > 1 ? qsTr("%1 conectados") : qsTr("%1 conectado")).arg(n) : qsTr("Ligado"))(q.bt.devices.values.filter(d => d.connected).length); on: q.bt?.enabled ?? false; more: q.bt !== null; onClicked: if (q.bt) q.bt.enabled = !q.bt.enabled; onOpened: Ui.page = "bt" }
            Tile { icon: Store.data.dnd ? "belloff" : "bell"; title: qsTr("Não perturbe"); detail: on ? qsTr("Ligado") : qsTr("Desligado"); on: Store.data.dnd; onClicked: Store.data.dnd = !on }
            Tile { icon: "moon"; title: qsTr("Luz noturna"); detail: on ? qsTr("Ligada") : qsTr("Desligada"); on: Store.data.night; onClicked: Store.data.night = !on }
            Tile { icon: "sun"; title: qsTr("Tema escuro"); detail: on ? qsTr("Ligado") : qsTr("Desligado"); on: Store.data.dark; onClicked: Store.data.dark = !on }
            Tile { icon: "keyb"; title: qsTr("Teclado"); detail: Session.layouts[Session.layout]?.name || qsTr("Padrão"); onClicked: Session.nextLayout() }
        }
        RowLayout {
            Layout.fillWidth: true; spacing: 4
            Slide { rolls: true; hint: qsTr("Volume"); icon: Sound.icon; value: Sound.volume; dimmed: Sound.muted; onMoved: v => Sound.set(v); onIconClicked: if (Sound.ready) Sound.out.audio.muted = !Sound.out.audio.muted }
            RoundButton { icon: "fwd"; hint: qsTr("Opções de som"); flat: true; onClicked: Ui.page = "snd" }
        }
        RowLayout {
            visible: Sound.mic !== null
            Layout.fillWidth: true; Layout.topMargin: -4; spacing: 4
            Slide { rolls: true; hint: qsTr("Microfone"); icon: Sound.micIcon; value: Sound.micVolume; dimmed: Sound.micMuted; onMoved: v => Sound.setMic(v); onIconClicked: Sound.muteMic() }
            RoundButton { icon: "fwd"; hint: qsTr("Escolher o microfone"); flat: true; onClicked: Ui.page = "snd" }
        }
        Rule { visible: q.player !== null }
        RowLayout {
            visible: q.player !== null
            Layout.fillWidth: true; spacing: 8
            Image { Layout.preferredWidth: 40; Layout.preferredHeight: 40; sourceSize: Qt.size(80, 80); fillMode: Image.PreserveAspectCrop; source: q.player?.trackArtUrl || Apps.icon(q.player?.desktopEntry ?? "") }
            ColumnLayout { spacing: 0; Label { Layout.fillWidth: true; bold: true; text: q.player?.trackTitle || q.player?.identity || "" } Label { Layout.fillWidth: true; dim: true; text: q.player?.trackArtist ?? "" } }
            RoundButton { icon: "prev"; hint: qsTr("Anterior"); flat: true; onClicked: q.player.previous() }
            RoundButton { icon: q.player?.isPlaying ? "pause" : "play"; hint: q.player?.isPlaying ? qsTr("Pausar") : qsTr("Tocar"); onClicked: q.player.togglePlaying() }
            RoundButton { icon: "next"; hint: qsTr("Próxima"); flat: true; onClicked: q.player.next() }
        }
        Rule {}
        UserRow {}
    }

    Slip {
        at: "net"
        Header { title: qsTr("Rede"); Toggle { visible: Net.wifi !== null; on: Net.radio; hint: qsTr("Rede sem fio"); onClicked: Net.setRadio(!on) } }
        NetPage { Layout.fillWidth: true }
    }
    Slip {
        at: "bt"
        Header { title: "Bluetooth"; Toggle { on: q.bt?.enabled ?? false; hint: "Bluetooth"; onClicked: q.bt.enabled = !on } }
        BtPage { Layout.fillWidth: true }
    }
    Slip {
        at: "snd"
        Header { title: qsTr("Som") }
        SoundPage { Layout.fillWidth: true }
    }
}
