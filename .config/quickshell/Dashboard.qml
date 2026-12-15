import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets

// Dashboard (controls + media + calendar + system + notifications). Styled like the bar: flat chips, one accent.
// Opens at the bar's right end, where the dashboard button is: below the top bar (Type-2),
// above the bottom bar (Type-1).
PanelWindow {
    id: win
    property var targetScreen: Quickshell.screens[0]
    property real progress: 0

    readonly property string greeting: {
        const h = clock.hours
        return h < 6 ? "Good night" : h < 12 ? "Good morning" : h < 18 ? "Good afternoon" : "Good evening"
    }

    function pickScreen() {
        const name = Compositor.focusedMonitorName
        const ss = Quickshell.screens
        for (let i = 0; i < ss.length; i++) if (ss[i].name === name) return ss[i]
        return ss[0]
    }

    screen: targetScreen
    visible: false
    color: "transparent"
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-dashboard"
    WlrLayershell.keyboardFocus: ShellState.dashboardOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    SystemClock { id: clock; precision: SystemClock.Seconds }

    Connections {
        target: ShellState
        function onDashboardOpenChanged() {
            if (ShellState.dashboardOpen) {
                win.targetScreen = win.pickScreen()
                calendar.reset()
                list.positionViewAtBeginning()
                win.visible = true
                closeAnim.stop()
                openAnim.restart()
                keys.forceActiveFocus()
            } else {
                openAnim.stop()
                closeAnim.restart()
            }
        }
    }

    NumberAnimation { id: openAnim; target: win; property: "progress"; to: 1; duration: 600; easing.type: Easing.OutCubic }
    NumberAnimation {
        id: closeAnim; target: win; property: "progress"; to: 0; duration: 220; easing.type: Easing.InCubic
        onFinished: if (!ShellState.dashboardOpen) win.visible = false
    }

    Item {
        id: keys
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: ShellState.dashboardOpen = false
    }

    // dim the screen; clicking outside closes
    Rectangle {
        anchors.fill: parent
        color: "#000000"
        opacity: 0.3 * win.progress
        MouseArea { anchors.fill: parent; onClicked: ShellState.dashboardOpen = false }
    }

    Item {
        id: card
        width: Math.min(940, win.width - 40)
        height: main.implicitHeight
        // bar geometry (see TypeN/Bar.qml):
        //   Type-1  bottom, 40px high, full width          -> above it
        //   Type-2  top, 6px margins, 30px high            -> below it, lined up with its right edge
        //   hidden  -> top right corner
        readonly property string bar: Config.barVisible ? Config.barType : ""
        readonly property bool fromBottom: bar === "Type-1"
        readonly property int edge: bar === "Type-2" ? 6 : bar === "" ? 8 : 4
        readonly property int topY: bar === "Type-2" ? 6 + 30 + 6 : 8
        readonly property real slide: (1 - win.progress) * 24
        x: win.width - width - edge
        y: fromBottom ? win.height - 40 - 6 - height + slide : topY - slide
        opacity: Math.min(1, win.progress * 1.5)
        scale: 0.97 + 0.03 * win.progress
        transformOrigin: fromBottom ? Item.BottomRight : Item.TopRight

        RectangularShadow {
            anchors.fill: panel
            radius: panel.radius
            blur: 24
            offset.y: 6
            color: "#66000000"
        }

        // window#waybar colours: bar background with a chip-coloured edge
        Rectangle {
            id: panel
            anchors.fill: parent
            radius: MenuTheme.radiusCard
            color: MenuTheme.bgAlpha
            border.width: 1
            border.color: MenuTheme.surface

            MouseArea { anchors.fill: parent }   // clicks inside the card don't close it

            // Menu strip on top (layout from ~/Pictures/wejfiowejfscs.png):
            //   Dashboard | Bar & Wallpaper |      ── full-width line ──      then the chosen page
            ColumnLayout {
                id: main
                anchors { left: parent.left; right: parent.right; top: parent.top }
                spacing: 0

                Item {
                    Layout.fillWidth: true
                    implicitHeight: 40

                    Row {
                        anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter }
                        spacing: 4

                        Repeater {
                            model: [{ id: "home", label: "Dashboard", icon: "space_dashboard" },
                                    { id: "settings", label: "Bar & Wallpaper", icon: "wallpaper" }]
                            delegate: Row {
                                id: menuItem
                                required property var modelData
                                required property int index
                                spacing: 4
                                anchors.verticalCenter: parent.verticalCenter

                                Rectangle {
                                    id: menuBtn
                                    readonly property bool active: ShellState.dashboardPage === menuItem.modelData.id
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: menuRow.implicitWidth + 20
                                    height: 28
                                    radius: MenuTheme.radius
                                    color: active ? MenuTheme.surface : menuArea.containsMouse ? Qt.alpha(MenuTheme.surface, 0.5) : "transparent"
                                    Behavior on color { ColorAnimation { duration: MenuTheme.animFast } }

                                    Row {
                                        id: menuRow
                                        anchors.centerIn: parent
                                        spacing: 6
                                        Icon {
                                            anchors.verticalCenter: parent.verticalCenter
                                            text: menuItem.modelData.icon
                                            size: 16
                                            fill: menuBtn.active ? 1 : 0
                                            color: menuBtn.active ? MenuTheme.accent : MenuTheme.subtext
                                        }
                                        StyledText {
                                            anchors.verticalCenter: parent.verticalCenter
                                            text: menuItem.modelData.label
                                            font.pixelSize: 13
                                            font.bold: true
                                            color: menuBtn.active ? MenuTheme.text : MenuTheme.subtext
                                        }
                                    }

                                    MouseArea {
                                        id: menuArea
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: ShellState.dashboardPage = menuItem.modelData.id
                                    }
                                }

                                // divider after every menu button
                                Rectangle { anchors.verticalCenter: parent.verticalCenter; width: 1; height: 18; color: MenuTheme.surface2 }
                            }
                        }
                    }
                }

                Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: MenuTheme.surface }

                RowLayout {
                    id: content
                    Layout.fillWidth: true
                    Layout.margins: 14
                    visible: ShellState.dashboardPage === "home"
                    spacing: 10

                    // ════════════ left column ════════════
                    ColumnLayout {
                        Layout.preferredWidth: 430
                        Layout.minimumWidth: 430
                        // without this the left column takes all the space and the right one gets 0 width
                        Layout.maximumWidth: 430
                        Layout.fillHeight: true
                        spacing: 10

                        // profile + power
                        Section {
                            Layout.fillWidth: true
                            order: 0
                            reveal: win.progress

                            RowLayout {
                                width: parent.width
                                spacing: 12

                                ClippingRectangle {
                                    Layout.preferredWidth: 44
                                    Layout.preferredHeight: 44
                                    radius: MenuTheme.radius
                                    color: MenuTheme.surface
                                    Icon { anchors.centerIn: parent; text: "person"; size: 26; fill: 1; color: MenuTheme.subtext; visible: face.status !== Image.Ready }
                                    Image {
                                        id: face
                                        anchors.fill: parent
                                        source: "file://" + Quickshell.env("HOME") + "/.face"
                                        fillMode: Image.PreserveAspectCrop
                                        asynchronous: true
                                        sourceSize.width: 108
                                        sourceSize.height: 108
                                    }
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 2
                                    StyledText {
                                        Layout.fillWidth: true
                                        text: win.greeting
                                        font.pixelSize: 14
                                        font.bold: true
                                        elide: Text.ElideRight
                                    }
                                    StyledText {
                                        Layout.fillWidth: true
                                        text: "\u{F303} " + (Quickshell.env("USER") || "user") + " · up " + SysInfo.uptimeText
                                        font.pixelSize: 12
                                        color: MenuTheme.subtext
                                        elide: Text.ElideRight
                                    }
                                }

                                Row {
                                    spacing: 4
                                    PowerButton { icon: "lock"; needConfirm: false; command: Compositor.lockCommand }
                                    PowerButton { icon: "logout"; command: Compositor.logoutCommand }
                                    PowerButton { icon: "restart_alt"; command: ["systemctl", "reboot"] }
                                    PowerButton { icon: "power_settings_new"; danger: true; command: ["systemctl", "poweroff"] }
                                }
                            }
                        }

                        // quick toggles
                        Section {
                            Layout.fillWidth: true
                            order: 1
                            reveal: win.progress

                            GridLayout {
                                width: parent.width
                                columns: 3
                                rowSpacing: 6
                                columnSpacing: 6

                                ToggleTile {
                                    Layout.fillWidth: true
                                    icon: Controls.wifiOn ? "wifi" : "wifi_off"
                                    label: "Wi-Fi"
                                    sub: Net.type === "wifi" ? Net.name : Controls.wifiOn ? "On" : "Off"
                                    active: Controls.wifiOn
                                    onToggled: Controls.setWifi(!Controls.wifiOn)
                                }
                                ToggleTile {
                                    Layout.fillWidth: true
                                    icon: Controls.btOn ? "bluetooth" : "bluetooth_disabled"
                                    label: "Bluetooth"
                                    sub: Controls.btOn ? "On" : "Off"
                                    active: Controls.btOn
                                    onToggled: Controls.setBt(!Controls.btOn)
                                }
                                ToggleTile {
                                    Layout.fillWidth: true
                                    icon: "do_not_disturb_on"
                                    label: "DND"
                                    sub: Notifs.dnd ? "On" : "Off"
                                    active: Notifs.dnd
                                    onToggled: Notifs.dnd = !Notifs.dnd
                                }
                                ToggleTile {
                                    Layout.fillWidth: true
                                    icon: "nightlight"
                                    label: "Night Light"
                                    sub: Controls.nightLight ? "4000K" : "Off"
                                    active: Controls.nightLight
                                    onToggled: Controls.nightLight = !Controls.nightLight
                                }
                                ToggleTile {
                                    Layout.fillWidth: true
                                    icon: Audio.micMuted ? "mic_off" : "mic"
                                    label: "Microphone"
                                    sub: Audio.micMuted ? "Muted" : "On"
                                    active: !Audio.micMuted
                                    onToggled: Audio.toggleMic()
                                }
                                ToggleTile {
                                    Layout.fillWidth: true
                                    icon: "screenshot_region"
                                    label: "Screenshot"
                                    sub: "Region"
                                    onToggled: Controls.screenshot()
                                }
                            }
                        }

                        // volume / mic
                        Section {
                            Layout.fillWidth: true
                            order: 2
                            reveal: win.progress

                            Column {
                                width: parent.width
                                spacing: 6

                                StyledText {
                                    width: parent.width
                                    text: "Output · " + Audio.sinkName
                                    font.pixelSize: 12
                                    color: MenuTheme.subtext
                                    elide: Text.ElideRight
                                }
                                PillSlider {
                                    width: parent.width
                                    icon: Audio.icon
                                    value: Audio.volume
                                    dim: Audio.muted
                                    onMoved: v => Audio.setVolume(v)
                                }
                                PillSlider {
                                    width: parent.width
                                    icon: Audio.micMuted ? "mic_off" : "mic"
                                    value: Audio.micVolume
                                    dim: Audio.micMuted
                                    onMoved: v => Audio.setMicVolume(v)
                                }
                            }
                        }

                        // system meters (stretches so both columns end on the same line)
                        Section {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            implicitHeight: sysCol.implicitHeight + padding * 2
                            order: 3
                            reveal: win.progress

                            Column {
                                id: sysCol
                                width: parent.width
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 8

                                RowLayout {
                                    width: parent.width
                                    spacing: 8
                                    Icon { text: "monitoring"; size: 17; fill: 1; color: MenuTheme.text }
                                    StyledText { text: "System Usage"; font.bold: true; font.pixelSize: 13 }
                                    Item { Layout.fillWidth: true }
                                }

                                Meter { width: parent.width; label: "CPU"; value: SysInfo.cpu }
                                Meter {
                                    width: parent.width; label: "RAM"; value: SysInfo.mem
                                    valueText: SysInfo.memUsedGb.toFixed(1) + " / " + Math.round(SysInfo.memTotalGb) + "G"
                                }
                                Meter { width: parent.width; visible: SysInfo.gpuAvailable; label: "GPU"; value: SysInfo.gpu }
                                Meter {
                                    width: parent.width; visible: SysInfo.gpuAvailable; label: "VRAM"
                                    value: SysInfo.vramTotal > 0 ? SysInfo.vramUsed / SysInfo.vramTotal : 0
                                    valueText: (SysInfo.vramUsed / 1024).toFixed(1) + " / " + Math.round(SysInfo.vramTotal / 1024) + "G"
                                }
                                Meter {
                                    width: parent.width; label: "TEMP"
                                    value: Math.min(1, SysInfo.cpuTemp / 100)
                                    valueText: Math.round(SysInfo.cpuTemp) + "°C" + (SysInfo.gpuAvailable ? " / " + Math.round(SysInfo.gpuTemp) + "°C" : "")
                                }

                                Row {
                                    topPadding: 2
                                    spacing: 16
                                    StyledText { text: "NET"; width: 44; font.pixelSize: 12; color: MenuTheme.subtext }
                                    Row {
                                        spacing: 3
                                        Icon { anchors.verticalCenter: parent.verticalCenter; text: "arrow_downward"; size: 14; color: MenuTheme.subtext }
                                        StyledText { text: SysInfo.fmtRate(SysInfo.rxRate); font.pixelSize: 12 }
                                    }
                                    Row {
                                        spacing: 3
                                        Icon { anchors.verticalCenter: parent.verticalCenter; text: "arrow_upward"; size: 14; color: MenuTheme.subtext }
                                        StyledText { text: SysInfo.fmtRate(SysInfo.txRate); font.pixelSize: 12 }
                                    }
                                }
                            }
                        }
                    }

                    // ════════════ right column ════════════
                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignTop
                        spacing: 10

                        // clock + calendar
                        Section {
                            Layout.fillWidth: true
                            order: 1
                            reveal: win.progress

                            RowLayout {
                                width: parent.width
                                spacing: 12

                                ColumnLayout {
                                    Layout.alignment: Qt.AlignTop
                                    spacing: 0
                                    Row {
                                        spacing: 4
                                        GradientText { text: Qt.formatTime(clock.date, "HH:mm"); pixelSize: 46 }
                                        StyledText {
                                            anchors.bottom: parent.bottom
                                            anchors.bottomMargin: 9
                                            text: Qt.formatTime(clock.date, "ss")
                                            font.pixelSize: 15
                                            color: MenuTheme.subtext
                                        }
                                    }
                                    StyledText {
                                        text: clock.date.toLocaleString(Qt.locale("en_US"), "dddd")
                                        font.pixelSize: 13
                                        font.bold: true
                                    }
                                    StyledText {
                                        text: clock.date.toLocaleString(Qt.locale("en_US"), "MMMM d, yyyy")
                                        font.pixelSize: 12
                                        color: MenuTheme.subtext
                                    }
                                }

                                Item { Layout.fillWidth: true }

                                Calendar {
                                    id: calendar
                                    today: clock.date
                                }
                            }
                        }

                        // media
                        MediaCard {
                            id: mediaCard
                            Layout.fillWidth: true
                            readonly property real t: Math.max(0, Math.min(1, (win.progress - 2 * 0.08) / 0.6))
                            opacity: t
                            transform: Translate { y: (1 - mediaCard.t) * 16 }
                        }

                        // notifications
                        Section {
                            Layout.fillWidth: true
                            order: 3
                            reveal: win.progress

                            Column {
                                width: parent.width
                                spacing: 8

                                RowLayout {
                                    width: parent.width
                                    spacing: 8
                                    Icon { text: "notifications"; size: 17; fill: 1; color: MenuTheme.text }
                                    StyledText { text: "Notifications"; font.bold: true; font.pixelSize: 13 }
                                    Rectangle {
                                        visible: Notifs.count > 0
                                        implicitWidth: countText.implicitWidth + 12
                                        implicitHeight: 18
                                        radius: MenuTheme.radius
                                        color: MenuTheme.accent
                                        StyledText { id: countText; anchors.centerIn: parent; text: Notifs.count; font.pixelSize: 11; font.bold: true; color: MenuTheme.bg }
                                    }
                                    Item { Layout.fillWidth: true }
                                    IconButton {
                                        icon: Notifs.dnd ? "notifications_paused" : "notifications_active"
                                        iconColor: Notifs.dnd ? MenuTheme.subtext : MenuTheme.text
                                        onClicked: Notifs.dnd = !Notifs.dnd
                                    }
                                    IconButton { icon: "delete_sweep"; onClicked: Notifs.clearAll() }
                                }

                                Item {
                                    width: parent.width
                                    height: 180

                                    Column {
                                        anchors.centerIn: parent
                                        visible: Notifs.count === 0
                                        spacing: 6
                                        Icon { anchors.horizontalCenter: parent.horizontalCenter; text: "notifications_off"; size: 30; color: MenuTheme.overlay }
                                        StyledText { text: "No notifications"; font.pixelSize: 12; color: MenuTheme.subtext }
                                    }

                                    ListView {
                                        id: list
                                        width: parent.width
                                        height: Math.min(contentHeight, parent.height)
                                        clip: true
                                        spacing: 6
                                        model: ScriptModel { values: Notifs.history }   // newest first
                                        // new entries are inserted at the top: keep the view there
                                        Connections {
                                            target: Notifs
                                            function onHistoryChanged() { Qt.callLater(list.positionViewAtBeginning) }
                                        }
                                        delegate: NotifCard {
                                            required property var modelData
                                            entry: modelData
                                            notif: modelData.live
                                            width: list.width
                                        }
                                        add: Transition {
                                            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 250 }
                                            NumberAnimation { property: "x"; from: 40; to: 0; duration: 300; easing.type: Easing.OutCubic }
                                        }
                                        remove: Transition {
                                            NumberAnimation { property: "opacity"; to: 0; duration: 200 }
                                            NumberAnimation { property: "x"; to: 60; duration: 200 }
                                        }
                                        displaced: Transition {
                                            NumberAnimation { properties: "y"; duration: 250; easing.type: Easing.OutCubic }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // "Bar & Wallpaper" page
                SettingsPage {
                    Layout.fillWidth: true
                    Layout.margins: 14
                    visible: ShellState.dashboardPage === "settings"
                }
            }
        }
    }
}
