pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: root
    property bool dashboardOpen: false
    property string dashboardPage: "home"      // "home" | "settings" (Bar & Wallpaper)

    property bool launcherOpen: false          // app launcher (Launcher.qml)

    // only one of the two is open at a time
    onDashboardOpenChanged: if (dashboardOpen) launcherOpen = false
    onLauncherOpenChanged: if (launcherOpen) dashboardOpen = false
    signal launcherSearch(string text)

    function toggleDashboard() {
        if (!dashboardOpen) dashboardPage = "home"
        dashboardOpen = !dashboardOpen
    }
    function openSettings() { dashboardPage = "settings"; dashboardOpen = true }
    signal wallpaperRequested(string path)
}
