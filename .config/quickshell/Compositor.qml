pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.I3

// Everything that differs between the two sessions this config runs in (Hyprland and sway).
// The I3 / Hyprland singletons connect on first use, so only touch the one of the running session.
Singleton {
    id: root
    // sway sets SWAYSOCK itself, so it wins over a Hyprland variable left in the environment
    readonly property bool hyprland: !!Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE") && !Quickshell.env("SWAYSOCK")
    readonly property string home: Quickshell.env("HOME")

    readonly property var lockCommand: ["hyprlock", "-c", home + (hyprland ? "/.config/hypr/hyprlock.conf" : "/.config/sway/hyprlock.conf")]
    // Hyprland: the same dispatcher as SUPER+M in hyprland.lua
    readonly property var logoutCommand: hyprland ? ["hyprctl", "dispatch", "hl.dsp.exit()"] : ["swaymsg", "exit"]

    readonly property string focusedMonitorName: {
        const m = hyprland ? Hyprland.focusedMonitor : I3.focusedMonitor
        return m ? m.name : ""
    }

    // [{ name, num }] of the workspaces on a screen (num < 0: not a numbered workspace)
    function workspaces(screen) {
        const mon = !screen ? null : hyprland ? Hyprland.monitorFor(screen) : I3.monitorFor(screen)
        const monName = mon ? mon.name : ""
        const ws = hyprland ? Hyprland.workspaces.values : I3.workspaces.values
        const list = []
        for (let i = 0; i < ws.length; i++) {
            const w = ws[i]
            // sway's scratchpad is "__i3_scratch", Hyprland's is "special:magic"
            if (w.name.startsWith("__") || w.name.startsWith("special")) continue
            if (monName && w.monitor && w.monitor.name !== monName) continue
            list.push({ name: w.name, num: hyprland ? w.id : w.number })
        }
        return list
    }

    // The workspace object; both kinds have .active, .urgent and .activate()
    function findWorkspace(name) {
        if (!hyprland) {
            I3.workspaces.values   // re-evaluate bindings when workspaces come and go
            return I3.findWorkspaceByName(name)
        }
        return Hyprland.workspaces.values.find(w => w.name === name) || null
    }

    function isEmpty(ws) {
        if (!ws) return true
        const o = ws.lastIpcObject
        if (hyprland) return !o || !o.windows
        // no tiled windows (sway's representation is "H[]" for an empty workspace)
        const r = o ? o.representation : null
        return !r || /^[HVTS]\[\]$/.test(r)
    }

    function activateWorkspace(name) {
        const ws = findWorkspace(name)
        if (ws) ws.activate()
        else if (!hyprland) I3.dispatch("workspace number " + name)
        else Hyprland.dispatch(Hyprland.usingLua ? "hl.dsp.focus({ workspace = " + name + " })" : "workspace " + name)
    }

    // window events don't refresh the workspace list (and its window counts) by themselves
    LazyLoader {
        active: !root.hyprland
        I3IpcListener {
            subscriptions: ["window"]
            onIpcEvent: refresh.restart()
        }
    }
    Connections {
        target: root.hyprland ? Hyprland : null
        function onRawEvent(event) {
            if (["openwindow", "closewindow", "movewindow", "createworkspace"].indexOf(event.name) !== -1) refresh.restart()
        }
    }
    Timer {
        id: refresh
        interval: 30
        onTriggered: root.hyprland ? Hyprland.refreshWorkspaces() : I3.refreshWorkspaces()
    }
}
