pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

// waybar의 pulseaudio 모듈 대체 (PipeWire 직접 연결)
Singleton {
    id: root
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var mic: Pipewire.defaultAudioSource

    readonly property bool ready: !!(sink && sink.audio)
    readonly property real volume: ready ? sink.audio.volume : 0
    readonly property bool muted: ready ? sink.audio.muted : false
    readonly property bool micReady: !!(mic && mic.audio)
    readonly property real micVolume: micReady ? mic.audio.volume : 0
    readonly property bool micMuted: micReady ? mic.audio.muted : true
    readonly property string sinkName: sink ? (sink.description || sink.name) : "No output device"

    readonly property string icon: muted ? "volume_off"
        : volume < 0.01 ? "volume_mute"
        : volume < 0.5 ? "volume_down" : "volume_up"

    function clamp(v) { return Math.max(0, Math.min(1, v)) }
    function setVolume(v) { if (!ready) return; sink.audio.muted = false; sink.audio.volume = clamp(v) }
    function toggleMute() { if (ready) sink.audio.muted = !sink.audio.muted }
    function setMicVolume(v) { if (!micReady) return; mic.audio.muted = false; mic.audio.volume = clamp(v) }
    function toggleMic() { if (micReady) mic.audio.muted = !mic.audio.muted }

    PwObjectTracker { objects: [Pipewire.defaultAudioSink, Pipewire.defaultAudioSource] }
}
