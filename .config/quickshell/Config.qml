pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Which bar to show — the same choice as WAYBAR_DIR in ~/.config/hypr/waybar/launch.sh.
//   "Type-1" | "Type-2"  ports of ~/.config/hypr/waybar/Type-N (folders Type1, Type2 here)
// Pick it in the Settings window (gear on the dashboard) or: qs ipc call bar set Type-2
// The choice is saved to ~/.local/state/quickshell/settings.json and kept across restarts;
// "Type-1" is used until something is saved.
Singleton {
    id: root
    readonly property var barTypes: ["Type-1", "Type-2"]
    property string barType: "Type-1"
    property bool barVisible: true      // qs ipc call bar toggle  (waybar's SIGUSR1; not saved)

    readonly property string stateDir: Quickshell.env("HOME") + "/.local/state/quickshell"
    property bool loaded: false

    onBarTypeChanged: if (loaded) saveTimer.restart()

    Timer {
        id: saveTimer
        interval: 300
        onTriggered: settingsFile.setText(JSON.stringify({ barType: root.barType }, null, 2) + "\n")
    }

    FileView {
        id: settingsFile
        path: root.stateDir + "/settings.json"
        printErrors: false
        onLoaded: {
            if (root.loaded) return
            try {
                const s = JSON.parse(text())
                if (root.barTypes.indexOf(s.barType) !== -1) root.barType = s.barType
            } catch (err) {}
            root.loaded = true
        }
        onLoadFailed: root.loaded = true
    }

    Component.onCompleted: Quickshell.execDetached(["mkdir", "-p", stateDir])
}
