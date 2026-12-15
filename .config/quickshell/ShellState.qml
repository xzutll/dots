pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: root
    property bool dashboardOpen: false
    property string dashboardPage: "home"      // "home" | "settings" (Bar & Wallpaper)

    property bool startOpen: false             // Windows 10 style Start menu (StartMenu.qml)

    // only one of the two is open at a time
    onDashboardOpenChanged: if (dashboardOpen) startOpen = false
    onStartOpenChanged: if (startOpen) dashboardOpen = false
    signal startSearch(string text)

    function toggleDashboard() {
        if (!dashboardOpen) dashboardPage = "home"
        dashboardOpen = !dashboardOpen
    }
    function openSettings() { dashboardPage = "settings"; dashboardOpen = true }
    signal wallpaperRequested(string path)
}
