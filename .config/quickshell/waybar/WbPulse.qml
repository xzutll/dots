pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

// waybar "pulseaudio" values: default sink {volume} {desc}, default source for {format_source}
Singleton {
    id: root
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource
    readonly property bool ready: !!(sink && sink.audio)

    readonly property int volume: ready ? Math.round(sink.audio.volume * 100) : 0
    readonly property bool muted: ready && sink.audio.muted
    readonly property int sourceVolume: source && source.audio ? Math.round(source.audio.volume * 100) : 0
    readonly property bool sourceMuted: !(source && source.audio) || source.audio.muted
    readonly property string desc: sink ? (sink.description || sink.name || "") : ""
    readonly property var props: sink && sink.properties ? sink.properties : ({})
    readonly property bool bluetooth: props["device.api"] === "bluez5"
    readonly property bool headphone: props["device.form-factor"] === "headphone"
        || (sink ? (sink.name + " " + desc).toLowerCase().indexOf("headphone") !== -1 : false)

    // waybar getIcon(): a port/form-factor key first, else "default" picked by volume
    function icon(icons) {
        if (!icons) return ""
        if (headphone && icons.headphone) return icons.headphone
        const d = icons["default"]
        if (!Array.isArray(d)) return d || ""
        const step = Math.floor(100 / d.length)
        return d[Math.max(0, Math.min(d.length - 1, Math.floor(volume / step)))]
    }

    // scroll: +/- step %, capped at "max-volume" (100)
    function change(step) {
        if (!ready) return
        const v = Math.max(0, Math.min(100, volume + step))
        sink.audio.volume = v / 100
    }

    PwObjectTracker { objects: [Pipewire.defaultAudioSink, Pipewire.defaultAudioSource] }
}
