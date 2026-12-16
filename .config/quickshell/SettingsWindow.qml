import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland

// Settings window in the middle of the screen: menu on the left, the chosen page on the right
// (layout after github.com/bgibson72/yahr-quickshell). Opened by the gear on the bar or the dashboard.
//   qs ipc call settings toggle
// Only exists while it is open (shell.qml's LazyLoader), so the thumbnails don't stay in memory.
// A new page: add it to `pages` and to the Loader at the bottom.
PanelWindow {
    id: win
    property real progress: 0

    readonly property var pages: [
        { id: "wallpaper", label: "Wallpaper", icon: "wallpaper" },
        { id: "bar", label: "Bar", icon: "bottom_navigation" }
    ]

    screen: {
        const name = Compositor.focusedMonitorName
        const ss = Quickshell.screens
        for (let i = 0; i < ss.length; i++) if (ss[i].name === name) return ss[i]
        return ss[0]
    }
    color: "transparent"
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-settings"
    WlrLayershell.keyboardFocus: ShellState.settingsOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    Component.onCompleted: { Wallpapers.rescan(); keys.forceActiveFocus(); openAnim.start() }
    Connections {
        target: ShellState
        function onSettingsOpenChanged() {
            if (ShellState.settingsOpen) { closeAnim.stop(); openAnim.restart() }
            else { openAnim.stop(); closeAnim.restart() }
        }
    }

    NumberAnimation { id: openAnim; target: win; property: "progress"; to: 1; duration: 350; easing.type: Easing.OutCubic }
    NumberAnimation {
        id: closeAnim; target: win; property: "progress"; to: 0; duration: 200; easing.type: Easing.InCubic
        onFinished: Qt.callLater(ShellState.unloadSettings)
    }

    Item {
        id: keys
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: ShellState.settingsOpen = false
    }

    // dim the screen; clicking outside closes
    Rectangle {
        anchors.fill: parent
        color: "#000000"
        opacity: 0.3 * win.progress
        MouseArea { anchors.fill: parent; onClicked: ShellState.settingsOpen = false }
    }

    Item {
        id: card
        width: Math.min(960, win.width - 40)
        height: Math.min(600, win.height - 100)
        anchors.centerIn: parent
        opacity: Math.min(1, win.progress * 1.5)
        scale: 0.97 + 0.03 * win.progress

        RectangularShadow {
            anchors.fill: panel
            radius: panel.radius
            blur: 24
            offset.y: 6
            color: "#66000000"
        }

        Rectangle {
            id: panel
            anchors.fill: parent
            radius: MenuTheme.radiusCard
            color: MenuTheme.bgAlpha
            border.width: 1
            border.color: MenuTheme.surface

            MouseArea { anchors.fill: parent }   // clicks inside the card don't close it

            // ── header ──
            Item {
                id: header
                anchors { left: parent.left; right: parent.right; top: parent.top }
                height: 44

                Row {
                    anchors { left: parent.left; leftMargin: 16; verticalCenter: parent.verticalCenter }
                    spacing: 8
                    Icon { anchors.verticalCenter: parent.verticalCenter; text: "settings"; size: 18; fill: 1; color: MenuTheme.accent }
                    StyledText { anchors.verticalCenter: parent.verticalCenter; text: "Settings"; font.pixelSize: 14; font.bold: true }
                }
                IconButton {
                    anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                    icon: "close"
                    onClicked: ShellState.settingsOpen = false
                }
            }
            Rectangle { id: line; anchors { left: parent.left; right: parent.right; top: header.bottom } height: 1; color: MenuTheme.surface }

            // ── menu ──
            Column {
                id: menu
                anchors { left: parent.left; top: line.bottom; margins: 14 }
                width: 170
                spacing: 4

                Repeater {
                    model: win.pages
                    delegate: Rectangle {
                        id: entry
                        required property var modelData
                        readonly property bool active: ShellState.settingsPage === modelData.id
                        width: menu.width
                        height: 36
                        radius: MenuTheme.radius
                        color: active ? MenuTheme.surface : entryArea.containsMouse ? Qt.alpha(MenuTheme.surface, 0.5) : "transparent"
                        Behavior on color { ColorAnimation { duration: MenuTheme.animFast } }

                        Row {
                            anchors { left: parent.left; leftMargin: 12; verticalCenter: parent.verticalCenter }
                            spacing: 10
                            Icon {
                                anchors.verticalCenter: parent.verticalCenter
                                text: entry.modelData.icon
                                size: 17
                                fill: entry.active ? 1 : 0
                                color: entry.active ? MenuTheme.accent : MenuTheme.subtext
                            }
                            StyledText {
                                anchors.verticalCenter: parent.verticalCenter
                                text: entry.modelData.label
                                font.bold: entry.active
                                color: entry.active ? MenuTheme.text : MenuTheme.subtext
                            }
                        }

                        MouseArea {
                            id: entryArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: ShellState.settingsPage = entry.modelData.id
                        }
                    }
                }
            }
            Rectangle {
                id: divider
                anchors { left: menu.right; leftMargin: 14; top: line.bottom; bottom: parent.bottom }
                width: 1
                color: MenuTheme.surface
            }

            // ── page ──
            Loader {
                anchors { left: divider.right; right: parent.right; top: line.bottom; bottom: parent.bottom; margins: 14 }
                sourceComponent: ShellState.settingsPage === "bar" ? barPage : wallpaperPage
                Component { id: wallpaperPage; SettingsWallpaper {} }
                Component { id: barPage; SettingsBar {} }
            }
        }
    }
}
