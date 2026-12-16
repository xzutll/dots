pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// The bar's settings, changed on the Settings window's "Bar" page. Which bar to show — the same choice as WAYBAR_DIR in ~/.config/hypr/waybar/launch.sh.
//   "Type-1" | "Type-2"  ports of ~/.config/hypr/waybar/Type-N (folders Type1, Type2 here)
// Also: qs ipc call bar set Type-2
// Everything is saved to ~/.local/state/quickshell/settings.json and kept across restarts;
// "Type-1" is used until something is saved.
Singleton {
    id: root
    readonly property var barTypes: ["Type-1", "Type-2"]
    property string barType: "Type-1"
    property bool clock24: true
    property var hiddenModules: []      // ids from barModules; an id counts for both bars
    readonly property var barModules: ({
        "Type-1": [{ id: "tray", label: "Tray" }, { id: "keyboard", label: "Input language" }, { id: "cpu", label: "CPU" },
                   { id: "memory", label: "RAM" }, { id: "network", label: "Network" }, { id: "volume", label: "Volume" },
                   { id: "notifications", label: "Notifications" }],
        "Type-2": [{ id: "tray", label: "Tray" }, { id: "keyboard", label: "Input language" },
                   { id: "notifications", label: "Notifications" }, { id: "volume", label: "Volume" }]
    })
    function shows(id) { return hiddenModules.indexOf(id) === -1 }
    function setModule(id, on) { hiddenModules = hiddenModules.filter(m => m !== id).concat(on ? [] : [id]) }

    property bool barVisible: true      // qs ipc call bar toggle  (waybar's SIGUSR1; not saved)

    readonly property string stateDir: Quickshell.env("HOME") + "/.local/state/quickshell"
    property bool loaded: false

    onBarTypeChanged: save()
    onClock24Changed: save()
    onHiddenModulesChanged: save()
    function save() { if (loaded) saveTimer.restart() }

    Timer {
        id: saveTimer
        interval: 300
        onTriggered: settingsFile.setText(JSON.stringify({ barType: root.barType, clock24: root.clock24, hiddenModules: root.hiddenModules }, null, 2) + "\n")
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
                if (typeof s.clock24 === "boolean") root.clock24 = s.clock24
                if (Array.isArray(s.hiddenModules)) root.hiddenModules = s.hiddenModules
            } catch (err) {}
            root.loaded = true
        }
        onLoadFailed: root.loaded = true
    }

    Component.onCompleted: Quickshell.execDetached(["mkdir", "-p", stateDir])
}
