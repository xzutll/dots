pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland

// Everything that talks to Hyprland: workspaces, focused monitor, lock, log out.
Singleton {
    id: root
    readonly property string home: Quickshell.env("HOME")

    readonly property var lockCommand: ["hyprlock", "-c", home + "/.config/hypr/hyprlock.conf"]
    // the same dispatcher as SUPER+M (~/.config/hypr/scripts/logout.sh)
    readonly property var logoutCommand: ["hyprctl", "dispatch", "hl.dsp.exit()"]

    readonly property string focusedMonitorName: Hyprland.focusedMonitor ? Hyprland.focusedMonitor.name : ""

    // [{ name, num }] of the workspaces on a screen (num < 0: not a numbered workspace)
    function workspaces(screen) {
        const mon = screen ? Hyprland.monitorFor(screen) : null
        const monName = mon ? mon.name : ""
        const ws = Hyprland.workspaces.values
        const list = []
        for (let i = 0; i < ws.length; i++) {
            const w = ws[i]
            if (w.name.startsWith("special")) continue   // "special:magic"
            if (monName && w.monitor && w.monitor.name !== monName) continue
            list.push({ name: w.name, num: w.id })
        }
        return list
    }

    // The workspace object; it has .active, .urgent and .activate()
    function findWorkspace(name) {
        return Hyprland.workspaces.values.find(w => w.name === name) || null
    }

    function isEmpty(ws) {
        const o = ws ? ws.lastIpcObject : null
        return !o || !o.windows
    }

    function activateWorkspace(name) {
        const ws = findWorkspace(name)
        if (ws) ws.activate()
        else Hyprland.dispatch(Hyprland.usingLua ? "hl.dsp.focus({ workspace = " + name + " })" : "workspace " + name)
    }

    // window events don't refresh the workspace list (and its window counts) by themselves
    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (["openwindow", "closewindow", "movewindow", "createworkspace"].indexOf(event.name) !== -1) refresh.restart()
        }
    }
    Timer {
        id: refresh
        interval: 30
        onTriggered: Hyprland.refreshWorkspaces()
    }
}
