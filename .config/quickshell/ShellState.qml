pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: root
    property bool dashboardOpen: false
    property bool settingsOpen: false          // SettingsWindow.qml
    property bool settingsLoaded: false        // the window exists (until its closing animation is over)
    property string settingsPage: "wallpaper"  // "wallpaper" | "bar"
    property bool launcherOpen: false          // app launcher (Launcher.qml)

    // only one of the three is open at a time
    onDashboardOpenChanged: if (dashboardOpen) { launcherOpen = false; settingsOpen = false }
    onLauncherOpenChanged: if (launcherOpen) { dashboardOpen = false; settingsOpen = false }
    onSettingsOpenChanged: if (settingsOpen) { dashboardOpen = false; launcherOpen = false; settingsLoaded = true }
    signal launcherSearch(string text)

    function toggleDashboard() { dashboardOpen = !dashboardOpen }
    function toggleSettings() { settingsOpen = !settingsOpen }
    function unloadSettings() { if (!settingsOpen) settingsLoaded = false }
}
