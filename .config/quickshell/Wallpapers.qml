pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// The wallpapers in ~/.config/sway/Wallpaper and the one in use (Settings window, "Wallpaper" page).
// The choice is saved to ~/.local/state/quickshell/wallpaper, which the startup lines of sway and Hyprland read.
Singleton {
    id: root
    property var list: []
    property string current: ""

    readonly property string home: Quickshell.env("HOME")
    readonly property string dir: home + "/.config/sway/Wallpaper"
    readonly property string stateFile: Config.stateDir + "/wallpaper"

    function rescan() { scan.running = true }

    // also: qs ipc call settings wallpaper /path/to/image
    function set(path) {
        current = path
        // same transition as the login lines in ~/.config/sway/config and ~/.config/hypr/modules/autostart.lua
        Quickshell.execDetached(["awww", "img", path, "--transition-type", "grow", "--transition-pos", "center",
                                 "--transition-duration", "2", "--transition-fps", "165"])
        // $1-current: link that Hyprland's lock screen uses as its background (hyprlock.conf)
        Quickshell.execDetached(["sh", "-c", 'mkdir -p "$(dirname "$1")" && printf %s "$2" > "$1" && ln -sfn "$2" "$1-current"', "sh", stateFile, path])
    }

    // image files (natural sort) + the wallpaper awww is showing now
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
