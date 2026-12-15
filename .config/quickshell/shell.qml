//@ pragma UseQApplication
//@ pragma IconTheme Adwaita
import QtQuick
import Quickshell
import Quickshell.Io
import qs.Type1 as Type1
import qs.Type2 as Type2

// 진입점: qs 로 실행 (~/.config/quickshell/shell.qml)
// 어떤 바를 쓸지는 Config.qml 의 barType (waybar launch.sh 의 WAYBAR_DIR 와 같은 역할)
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

    // qs ipc call bar set Type-2 / qs ipc call bar toggle / qs ipc call bar get
    IpcHandler {
        target: "bar"
        function set(type: string): void { if (Config.barTypes.indexOf(type) !== -1) Config.barType = type }
        function get(): string { return Config.barType }
        function toggle(): void { Config.barVisible = !Config.barVisible }
    }

    // sway / Hyprland 키바인딩에서 호출:  qs ipc call dashboard toggle
    IpcHandler {
        target: "dashboard"
        function toggle(): void { ShellState.toggleDashboard() }
        function open(): void { ShellState.dashboardOpen = true }
        function close(): void { ShellState.dashboardOpen = false }
    }

    // qs ipc call launcher toggle  (SUPER+R and the bars' Arch button) / launcher search fire
    IpcHandler {
        target: "launcher"
        function toggle(): void { ShellState.launcherOpen = !ShellState.launcherOpen }
        function open(): void { ShellState.launcherOpen = true }
        function close(): void { ShellState.launcherOpen = false }
        function search(text: string): void { ShellState.launcherSearch(text) }
    }

    // qs ipc call settings toggle  (the dashboard's "Bar & Wallpaper" page)
    IpcHandler {
        target: "settings"
        function toggle(): void { if (ShellState.dashboardOpen && ShellState.dashboardPage === "settings") ShellState.dashboardOpen = false; else ShellState.openSettings() }
        function open(): void { ShellState.openSettings() }
        function close(): void { ShellState.dashboardOpen = false }
        function wallpaper(path: string): void { ShellState.wallpaperRequested(path) }
    }

    IpcHandler {
        target: "dnd"
        function toggle(): void { Notifs.dnd = !Notifs.dnd }
    }
}
