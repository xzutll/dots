pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property real cpu: 0          // 0..1
    property real mem: 0          // 0..1
    property real memUsedGb: 0
    property real memTotalGb: 0
    property real cpuTemp: 0      // °C
    property bool gpuAvailable: false
    property int gpuTries: 0
    property real gpu: 0          // 0..1
    property real gpuTemp: 0
    property real vramUsed: 0     // MiB
    property real vramTotal: 0
    property real rxRate: 0       // B/s
    property real txRate: 0
    property real uptime: 0       // s
    property string hostname: ""

    property var _lastCpu: null
    property var _lastNet: null

    readonly property string uptimeText: {
        const d = Math.floor(uptime / 86400), h = Math.floor(uptime % 86400 / 3600), m = Math.floor(uptime % 3600 / 60)
        return d > 0 ? `${d}d ${h}h` : h > 0 ? `${h}h ${m}m` : `${m}m`
    }

    function fmtRate(b) {
        if (b >= 1048576) return (b / 1048576).toFixed(1) + " MB/s"
        if (b >= 1024) return Math.round(b / 1024) + " KB/s"
        return Math.round(b) + " B/s"
    }

    function sample() {
        stat.reload(); meminfo.reload(); netdev.reload(); uptimeFile.reload()
        tempProc.running = true
        if (root.gpuAvailable || root.gpuTries < 2) { root.gpuTries++; gpuProc.running = true }
    }

    // only polled while the dashboard is open
    Timer {
        interval: 2000
        running: ShellState.dashboardOpen
        repeat: true
        triggeredOnStart: true
        onTriggered: root.sample()
        onRunningChanged: if (running) {
            // reset the baselines, or the first values would average the time it was closed
            root._lastCpu = null
            root._lastNet = null
            secondSample.restart()
        }
    }
    Timer { id: secondSample; interval: 500; onTriggered: root.sample() }

    FileView {
        id: stat
        path: "/proc/stat"
        onLoaded: {
            const p = text().split("\n")[0].trim().split(/\s+/).slice(1).map(Number)
            const idle = p[3] + (p[4] || 0)
            let total = 0
            for (let i = 0; i < p.length; i++) total += p[i]
            if (root._lastCpu) {
                const dt = total - root._lastCpu.total
                const di = idle - root._lastCpu.idle
                root.cpu = dt > 0 ? Math.max(0, 1 - di / dt) : 0
            }
            root._lastCpu = { total: total, idle: idle }
        }
    }

    FileView {
        id: meminfo
        path: "/proc/meminfo"
        onLoaded: {
            const t = text()
            const total = parseInt(t.match(/MemTotal:\s+(\d+)/)[1])
            const avail = parseInt(t.match(/MemAvailable:\s+(\d+)/)[1])
            root.memTotalGb = total / 1048576
            root.memUsedGb = (total - avail) / 1048576
            root.mem = total > 0 ? (total - avail) / total : 0
        }
    }

    FileView {
        id: netdev
        path: "/proc/net/dev"
        onLoaded: {
            const lines = text().trim().split("\n").slice(2)
            let rx = 0, tx = 0
            for (let i = 0; i < lines.length; i++) {
                const idx = lines[i].indexOf(":")
                const ifname = lines[i].slice(0, idx).trim()
                if (/^(lo|docker|veth|br-|virbr|tun|wg)/.test(ifname)) continue
                const n = lines[i].slice(idx + 1).trim().split(/\s+/)
                rx += Number(n[0]); tx += Number(n[8])
            }
            const now = Date.now()
            if (root._lastNet) {
                const dt = (now - root._lastNet.t) / 1000
                if (dt > 0) {
                    root.rxRate = Math.max(0, (rx - root._lastNet.rx) / dt)
                    root.txRate = Math.max(0, (tx - root._lastNet.tx) / dt)
                }
            }
            root._lastNet = { rx: rx, tx: tx, t: now }
        }
    }

    FileView {
        id: uptimeFile
        path: "/proc/uptime"
        onLoaded: root.uptime = parseFloat(text())
    }

    FileView {
        path: "/etc/hostname"
        onLoaded: root.hostname = text().trim()
    }

    Process {
        id: tempProc
        command: ["sh", "-c", "for h in /sys/class/hwmon/hwmon*; do case $(cat $h/name) in k10temp|coretemp|zenpower) cat $h/temp1_input; exit;; esac; done"]
        stdout: StdioCollector { onStreamFinished: { const v = parseInt(text); if (!isNaN(v)) root.cpuTemp = v / 1000 } }
    }

    // gives up after 2 tries without nvidia-smi
    Process {
        id: gpuProc
        command: ["nvidia-smi", "--query-gpu=utilization.gpu,temperature.gpu,memory.used,memory.total", "--format=csv,noheader,nounits"]
        stdout: StdioCollector {
            onStreamFinished: {
                const p = text.trim().split("\n")[0].split(",").map(s => parseFloat(s))
                if (p.length >= 4 && !isNaN(p[0])) {
                    root.gpuAvailable = true
                    root.gpu = p[0] / 100
                    root.gpuTemp = p[1]
                    root.vramUsed = p[2]
                    root.vramTotal = p[3]
                }
            }
        }
    }
}
