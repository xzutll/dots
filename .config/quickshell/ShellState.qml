pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: root
    property bool dashboardOpen: false
    property string dashboardPage: "home"      // "home" | "settings" (Bar & Wallpaper)

    function toggleDashboard() {
        if (!dashboardOpen) dashboardPage = "home"
        dashboardOpen = !dashboardOpen
    }
    function openSettings() { dashboardPage = "settings"; dashboardOpen = true }
    signal wallpaperRequested(string path)
}
