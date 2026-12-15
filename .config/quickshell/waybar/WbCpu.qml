pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// waybar "cpu": {usage} = busy share of all CPUs since the previous poll, every 10 s
// (the first value is the average since boot, like waybar's first read).
Singleton {
    id: root
    property int usage: 0
    property var last: ({ total: 0, idle: 0 })

    FileView {
        id: stat
        path: "/proc/stat"
        onLoaded: {
            const p = text().split("\n")[0].trim().split(/\s+/).slice(1).map(Number)
            const idle = p[3] + (p[4] || 0)
            let total = 0
            for (let i = 0; i < p.length; i++) total += p[i]
            const dt = total - root.last.total
            const di = idle - root.last.idle
            root.usage = dt > 0 ? Math.round(100 * (dt - di) / dt) : 0
            root.last = { total: total, idle: idle }
        }
    }

    Timer {
        interval: 10000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: stat.reload()
    }
}
