pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// waybar의 network 모듈 대체 (nmcli 폴링)
Singleton {
    id: root
    property string type: ""      // "ethernet" | "wifi" | ""
    property string name: ""
    property int strength: 0
    readonly property bool connected: type !== ""
    readonly property string icon: type === "ethernet" ? "lan"
        : type === "wifi" ? (strength > 66 ? "wifi" : strength > 33 ? "wifi_2_bar" : "wifi_1_bar")
        : "signal_disconnected"

    function parse(out) {
        const parts = out.split("---")
        let t = "", n = ""
        const lines = (parts[0] || "").trim().split("\n")
        for (let i = 0; i < lines.length; i++) {
            const f = lines[i].split(":")
            if (!f[1] || !f[1].startsWith("connected")) continue
            if (f[0] === "ethernet") { t = "ethernet"; n = f.slice(2).join(":"); break }
            if (f[0] === "wifi" && t === "") { t = "wifi"; n = f.slice(2).join(":") }
        }
        root.type = t
        root.name = n.replace(/\\:/g, ":")
        const s = (parts[1] || "").trim().split(":")[1]
        root.strength = parseInt(s) || 0
    }

    Process {
        id: proc
        command: ["sh", "-c", "nmcli -t -f TYPE,STATE,CONNECTION device status; echo ---; nmcli -t -f ACTIVE,SIGNAL device wifi list --rescan no 2>/dev/null | grep '^yes' | head -1"]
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
