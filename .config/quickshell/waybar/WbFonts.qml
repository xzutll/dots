pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// The font Pango falls back to for CJK text, asked from fontconfig the same way Pango does
// (first family in `fc-match -s <family>` order that has Hangul). Here: Noto Sans Mono CJK KR.
Singleton {
    id: root
    property var cjkFor: ({})

    function cjk(family) {
        const f = cjkFor[family]
        if (f === undefined) Qt.callLater(root.request, family)   // not from inside a binding
        return f || ""
    }

    property var queue: []
    function request(family) {
        if (queue.indexOf(family) !== -1) return
        queue = queue.concat([family])
        if (!proc.running) next()
    }
    function next() {
        if (queue.length === 0) return
        proc.family = queue[0]
        proc.running = true
    }

    Process {
        id: proc
        property string family: ""
        command: ["sh", "-c", "has=$(fc-list ':charset=ac00' family | tr ',' '\\n' | sort -u); "
            + "fc-match -s \"$1\" family | while IFS= read -r f; do f=${f%%,*}; "
            + "printf '%s\\n' \"$has\" | grep -qxF \"$f\" && { echo \"$f\"; break; }; done", "sh", family]
        stdout: StdioCollector {
            onStreamFinished: {
                const o = Object.assign({}, root.cjkFor)
                o[proc.family] = text.trim()
                root.cjkFor = o
                root.queue = root.queue.slice(1)
                root.next()
            }
        }
    }
}
