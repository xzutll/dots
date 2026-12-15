pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Type-2 "custom/keyboard" (scripts/keyboard.sh): fcitx5 input method, polled every second.
Singleton {
    id: root
    property string alt: "en"          // "ko" when fcitx5 is in hangul
    readonly property string tooltip: alt === "ko" ? "Input: Korean (Hangul) · click to switch"
                                                    : "Input: English (US) · click to switch"

    // on-click: "fcitx5-remote -t; pkill -RTMIN+10 waybar"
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
