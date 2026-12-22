import QtQuick
import QtQuick.Layouts
import Quickshell

// Som e microfone: usada no painel rápido e nas Configurações.
ColumnLayout {
    spacing: 12
    component Heading: Label { bold: true; font.pixelSize: 13 }
    Slide { hint: qsTr("Volume"); icon: Sound.icon; value: Sound.volume; dimmed: Sound.muted; onMoved: v => Sound.set(v); onIconClicked: if (Sound.ready) Sound.out.audio.muted = !Sound.out.audio.muted }
    Heading { text: qsTr("Sair por") }
    Repeater { model: ScriptModel { values: Sound.outs } MenuRow { required property var modelData; icon: /head|fone/i.test(modelData.name + Sound.label(modelData)) ? "head" : "vol"; text: Sound.label(modelData); picked: modelData === Sound.out; mark: picked ? "check" : ""; onClicked: Sound.use(modelData) } }
    Label { visible: !Sound.outs.length; dim: true; text: qsTr("Nenhuma saída de som.") }
    Heading { text: qsTr("Microfone") }
    Slide { visible: Sound.mic !== null; hint: qsTr("Microfone"); icon: Sound.micIcon; value: Sound.micVolume; dimmed: Sound.micMuted; onMoved: v => Sound.setMic(v); onIconClicked: Sound.muteMic() }
    Repeater { model: ScriptModel { values: Sound.mics } MenuRow { required property var modelData; icon: "mic"; text: Sound.label(modelData); picked: modelData === Sound.mic; mark: picked ? "check" : ""; onClicked: Sound.useMic(modelData) } }
    Label { visible: Sound.mic === null; dim: true; text: qsTr("Nenhum microfone.") }
    Heading { visible: Sound.apps.length > 0; text: qsTr("Volume por app") }
    Repeater { model: ScriptModel { values: Sound.apps } Slide { required property var modelData; hint: Sound.label(modelData); source: Apps.icon(modelData.properties["application.icon-name"] || modelData.properties["application.name"] || modelData.name); value: modelData.audio?.volume ?? 0; dimmed: modelData.audio?.muted ?? false; onMoved: v => modelData.audio.volume = v } }
}
