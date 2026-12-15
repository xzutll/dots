pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// waybar "network": the interface of the default route.
// state: "ethernet" | "wifi" | "linked" (no IPv4 address) | "disconnected"
Singleton {
    id: root
    property string state: "disconnected"
    property string ifname: ""
    property string ipaddr: ""
    property int cidr: 0
    property string gwaddr: ""
    property string essid: ""
    property int signalStrength: 0

    function parse(out) {
        const parts = out.split("@@\n")
        let routes = [], addrs = []
        try { routes = JSON.parse(parts[0] || "[]") } catch (e) {}
        try { addrs = JSON.parse(parts[1] || "[]") } catch (e) {}
        const wireless = (parts[2] || "").split("\n").filter(s => s !== "")
        const route = routes.length > 0 ? routes[0] : null
        if (!route) {
            root.state = "disconnected"
            root.ifname = ""; root.ipaddr = ""; root.cidr = 0; root.gwaddr = ""; root.essid = ""; root.signalStrength = 0
            return
        }
        root.ifname = route.dev || ""
        root.gwaddr = route.gateway || ""
        const link = addrs.find(a => a.ifname === root.ifname)
        const inet = link && link.addr_info ? link.addr_info.find(i => i.family === "inet") : null
        root.ipaddr = inet ? inet.local : ""
        root.cidr = inet ? inet.prefixlen : 0
        const isWifi = wireless.indexOf(root.ifname) !== -1
        if (isWifi) {
            const f = (parts[3] || "").trim().replace(/\\:/g, "\u0001").split(":")
            root.essid = (f[1] || "").replace(/\u0001/g, ":")
            root.signalStrength = parseInt(f[2]) || 0
        } else {
            root.essid = ""
            root.signalStrength = 0
        }
        root.state = !inet ? "linked" : isWifi ? "wifi" : "ethernet"
    }

    Process {
        id: proc
        command: ["sh", "-c", "ip -j route show default; echo @@; ip -j -4 addr show; echo @@; "
            + "for d in /sys/class/net/*; do [ -d \"$d/wireless\" ] && basename \"$d\"; done; echo @@; "
            + "nmcli -t -f ACTIVE,SSID,SIGNAL device wifi list --rescan no 2>/dev/null | grep '^yes' | head -n1"]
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
