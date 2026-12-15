pragma Singleton
import QtQuick
import Quickshell
import qs as Shell

// "hyprland/workspaces": the workspaces of a screen, sorted by number, plus the
// persistent ones ("persistent-workspaces": { "*": N } => 1..N).
// Works on Hyprland and sway; the compositor-specific part is ../Compositor.qml.
Singleton {
    id: root

    function names(screen, persistent) {
        const list = Shell.Compositor.workspaces(screen)
        for (let n = 1; n <= (persistent || 0); n++)
            if (!list.some(e => e.name === String(n))) list.push({ name: String(n), num: n })
        const key = e => e.num >= 0 ? e.num : 1e9
        list.sort((a, b) => key(a) - key(b) || a.name.localeCompare(b.name))
        return list.map(e => e.name)
    }

    function find(name) { return Shell.Compositor.findWorkspace(name) }
    function isEmpty(ws) { return Shell.Compositor.isEmpty(ws) }
    function activate(name) { Shell.Compositor.activateWorkspace(name) }
}
