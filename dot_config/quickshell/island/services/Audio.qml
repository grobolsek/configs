pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    id: root
    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource
    readonly property bool sinkReady: sink?.ready ?? false
    readonly property real volume: sink?.audio?.volume ?? 0
    readonly property bool muted: sink?.audio?.muted ?? false
    readonly property real micVolume: source?.audio?.volume ?? 0
    readonly property bool micMuted: source?.audio?.muted ?? false
    readonly property string icon: muted ? "volume-mute" : volume < 0.5 ? "volume-low" : "volume"
    readonly property var sinks: Pipewire.nodes.values.filter(n => n.isSink && !n.isStream && n.audio)

    function setVolume(v) { if (sink?.audio) { sink.audio.muted = false; sink.audio.volume = Math.max(0, Math.min(1, v)); } }
    function setMic(v) { if (source?.audio) source.audio.volume = Math.max(0, Math.min(1, v)); }
    function toggleMute() { if (sink?.audio) sink.audio.muted = !sink.audio.muted; }
    function toggleMic() { if (source?.audio) source.audio.muted = !source.audio.muted; }
    function label(n) { return n.description || n.nickname || n.name; }

    function flash() { Flash.show(icon, Math.round(volume * 100) + "%", muted ? 0 : volume); }
    onVolumeChanged: flash()
    onMutedChanged: flash()
    onMicMutedChanged: Flash.show(micMuted ? "mic-off" : "mic", micMuted ? "Mic off" : "Mic on", -1)

    PwObjectTracker { objects: [root.sink, root.source] }
}
