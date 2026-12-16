pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// waybar의 network 모듈 대체 (nmcli 폴링)
Singleton {
    id: root
    property string type: ""      // "ethernet" | "wifi" | ""
    property string name: ""

    function parse(out) {
        let t = "", n = ""
        const lines = out.trim().split("\n")
        for (let i = 0; i < lines.length; i++) {
            const f = lines[i].split(":")
            if (!f[1] || !f[1].startsWith("connected")) continue
            if (f[0] === "ethernet") { t = "ethernet"; n = f.slice(2).join(":"); break }
            if (f[0] === "wifi" && t === "") { t = "wifi"; n = f.slice(2).join(":") }
        }
        root.type = t
        root.name = n.replace(/\\:/g, ":")
    }

    Process {
        id: proc
        command: ["nmcli", "-t", "-f", "TYPE,STATE,CONNECTION", "device", "status"]
        stdout: StdioCollector { onStreamFinished: root.parse(text) }
    }

    Timer {
        interval: 5000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: proc.running = true
    }
}
