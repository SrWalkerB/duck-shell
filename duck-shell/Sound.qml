pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    id: sound
    readonly property PwNode out: Pipewire.defaultAudioSink
    readonly property PwNode mic: Pipewire.defaultAudioSource
    readonly property var nodes: Pipewire.nodes.values.filter(n => n.audio)
    readonly property var outs: nodes.filter(n => n.isSink && !n.isStream)
    readonly property var mics: nodes.filter(n => !n.isSink && !n.isStream)
    readonly property var apps: nodes.filter(n => n.isSink && n.isStream)
    readonly property bool ready: out?.audio != null
    readonly property bool muted: !ready || out.audio.muted
    readonly property real volume: ready ? out.audio.volume : 0
    readonly property string icon: muted || volume === 0 ? "mute" : volume < .4 ? "low" : "vol"
    function use(n) { Pipewire.preferredDefaultAudioSink = n; }
    function label(n) { return n?.description || n?.nickname || n?.name || qsTr("Som"); }
    readonly property bool micMuted: mic?.audio?.muted ?? true
    readonly property real micVolume: mic?.audio?.volume ?? 0
    readonly property string micIcon: micMuted ? "micoff" : "mic"
    function setMic(v) { if (mic?.audio) { mic.audio.muted = false; mic.audio.volume = Math.max(0, Math.min(1, v)); } }
    function muteMic() { if (mic?.audio) mic.audio.muted = !mic.audio.muted; }
    function useMic(n) { Pipewire.preferredDefaultAudioSource = n; }
    function set(v) { if (ready) { out.audio.muted = false; out.audio.volume = Math.max(0, Math.min(1, v)); } }
    PwObjectTracker { objects: [...sound.outs, ...sound.mics, ...sound.apps] }

    // Avisa o indicador da tela quando o volume muda, menos na carga inicial.
    signal changed()
    property bool settled: false
    onVolumeChanged: if (settled) changed()
    onMutedChanged: if (settled) changed()
    onOutChanged: { settled = false; settle.restart(); }
    Timer { id: settle; interval: 1500; running: true; onTriggered: sound.settled = true }
}
