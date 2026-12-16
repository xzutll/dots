//@ pragma UseQApplication
//@ pragma IconTheme Adwaita
import QtQuick
import Quickshell
import Quickshell.Io
import qs.Type1 as Type1
import qs.Type2 as Type2

ShellRoot {
    Variants {
        model: Quickshell.screens
        delegate: Component {
            Scope {
                id: screenScope
                required property var modelData

                LazyLoader {
                    active: Config.barVisible && Config.barType === "Type-1"
                    Type1.Bar { modelData: screenScope.modelData }
                }
                LazyLoader {
                    active: Config.barVisible && Config.barType === "Type-2"
                    Type2.Bar { modelData: screenScope.modelData }
                }
            }
        }
    }

    Dashboard {}
    NotifPopups {}
    Launcher {}
    LazyLoader { active: ShellState.settingsLoaded; SettingsWindow {} }

    IpcHandler {
        target: "bar"
        function set(type: string): void { if (Config.barTypes.indexOf(type) !== -1) Config.barType = type }
        function get(): string { return Config.barType }
        function toggle(): void { Config.barVisible = !Config.barVisible }
    }

    IpcHandler {
        target: "dashboard"
        function toggle(): void { ShellState.toggleDashboard() }
        function open(): void { ShellState.dashboardOpen = true }
        function close(): void { ShellState.dashboardOpen = false }
    }

    IpcHandler {
        target: "launcher"
        function toggle(): void { ShellState.launcherOpen = !ShellState.launcherOpen }
        function open(): void { ShellState.launcherOpen = true }
        function close(): void { ShellState.launcherOpen = false }
        function search(text: string): void { ShellState.launcherSearch(text) }
    }

    IpcHandler {
        target: "settings"
        function toggle(): void { ShellState.toggleSettings() }
        function open(): void { ShellState.settingsOpen = true }
        function close(): void { ShellState.settingsOpen = false }
        function wallpaper(path: string): void { Wallpapers.set(path) }
    }

    IpcHandler {
        target: "dnd"
        function toggle(): void { Notifs.dnd = !Notifs.dnd }
    }
}
