pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// waybar "memory": {percentage} = (MemTotal - MemAvailable) / MemTotal, {used} in GiB, every 30 s
Singleton {
    id: root
    property int percentage: 0
    property real used: 0

    FileView {
        id: meminfo
        path: "/proc/meminfo"
        onLoaded: {
            const t = text()
            const total = parseInt(t.match(/MemTotal:\s+(\d+)/)[1])
            const avail = parseInt(t.match(/MemAvailable:\s+(\d+)/)[1])
            root.used = (total - avail) / 1048576
            root.percentage = total > 0 ? Math.round(100 * (total - avail) / total) : 0
        }
    }

    Timer {
        interval: 30000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: meminfo.reload()
    }
}
