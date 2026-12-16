pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property string alt: "en"
    readonly property string tooltip: alt === "ko" ? "Input: Korean (Hangul) · click to switch"
                                                    : "Input: English (US) · click to switch"

    function toggle() {
        Quickshell.execDetached(["fcitx5-remote", "-t"])
        refresh.restart()
    }

    Process {
        id: proc
        command: ["fcitx5-remote", "-n"]
        stdout: StdioCollector { onStreamFinished: root.alt = text.trim().startsWith("hangul") ? "ko" : "en" }
    }

    Timer { id: refresh; interval: 100; onTriggered: proc.running = true }
    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: proc.running = true
    }
}
