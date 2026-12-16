pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: root
    property bool dashboardOpen: false
    property bool settingsOpen: false
    property bool settingsLoaded: false        // stays true until the closing animation ends
    property string settingsPage: "wallpaper"  // "wallpaper" | "bar"
    property bool launcherOpen: false

    onDashboardOpenChanged: if (dashboardOpen) { launcherOpen = false; settingsOpen = false }
    onLauncherOpenChanged: if (launcherOpen) { dashboardOpen = false; settingsOpen = false }
    onSettingsOpenChanged: if (settingsOpen) { dashboardOpen = false; launcherOpen = false; settingsLoaded = true }
    signal launcherSearch(string text)

    function toggleDashboard() { dashboardOpen = !dashboardOpen }
    function toggleSettings() { settingsOpen = !settingsOpen }
    function unloadSettings() { if (!settingsOpen) settingsLoaded = false }
}
