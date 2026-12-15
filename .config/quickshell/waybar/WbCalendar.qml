pragma Singleton
import QtQuick
import Quickshell

// waybar clock {calendar} (mode "month", en_US locale: weeks start on Sunday)
// returned as tooltip lines for WbTooltip.
Singleton {
    readonly property var en: Qt.locale("en_US")

    function format(date, pattern) { return en.toString(date, pattern) }

    // size/family: the <tt><small> span. todayStyle: the "today" format (<b><u>{}</u></b>) or none
    function lines(date, size, family, todayStyle) {
        const y = date.getFullYear(), m = date.getMonth(), today = date.getDate()
        const first = new Date(y, m, 1).getDay()
        const days = new Date(y, m + 1, 0).getDate()
        const seg = t => ({ text: t, size: size, family: family })
        const out = [[seg(en.toString(date, "MMMM yyyy"))], [seg("Su Mo Tu We Th Fr Sa")]]

        const cells = []
        for (let i = 0; i < first; i++) cells.push(null)
        for (let d = 1; d <= days; d++) cells.push(d)
        for (let r = 0; r < cells.length; r += 7) {
            const week = cells.slice(r, r + 7)
            const line = []
            let buf = ""
            for (let i = 0; i < week.length; i++) {
                const d = week[i]
                const sep = i > 0 ? " " : ""
                if (d === null) { buf += sep + "  "; continue }
                const num = String(d)
                buf += sep + (num.length < 2 ? " " : "")
                if (d === today && todayStyle) {
                    line.push(seg(buf))
                    line.push({ text: num, size: size, family: family, bold: true, underline: true })
                    buf = ""
                } else {
                    buf += num
                }
            }
            if (buf !== "") line.push(seg(buf))
            out.push(line)
        }
        return out
    }
}
