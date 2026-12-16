pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property var list: []
    property string current: ""

    readonly property string home: Quickshell.env("HOME")
    readonly property string dir: home + "/.config/hypr/Wallpaper"
    readonly property string stateFile: Config.stateDir + "/wallpaper"

    function rescan() { scan.running = true }

    function set(path) {
        current = path
        Quickshell.execDetached(["awww", "img", path, "--transition-type", "grow", "--transition-pos", "center",
                                 "--transition-duration", "2", "--transition-fps", "165"])
        // $1-current: link that hyprlock uses as its background
        Quickshell.execDetached(["sh", "-c", 'mkdir -p "$(dirname "$1")" && printf %s "$2" > "$1" && ln -sfn "$2" "$1-current"', "sh", stateFile, path])
    }

    Process {
        id: scan
        command: ["sh", "-c",
            'find "$1" -maxdepth 1 -type f \\( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" -o -iname "*.gif" -o -iname "*.bmp" \\) | sort -V; echo ---; awww query 2>/dev/null',
            "sh", root.dir]
        stdout: StdioCollector {
            onStreamFinished: {
                const parts = text.split("---\n")
                root.list = (parts[0] || "").split("\n").filter(l => l !== "")
                const m = (parts[1] || "").match(/image: (.+)$/m)
                if (m) root.current = m[1].trim()
            }
        }
    }
}
