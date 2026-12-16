import QtQuick
import Quickshell
import Quickshell.Wayland
import qs as Shell
import qs.waybar

// Port of ~/.config/hypr/waybar/Type-2 (config.jsonc + style.css + scripts/).
// hyprland/workspaces -> Hyprland or sway workspaces (Compositor.qml), dunst -> Quickshell's notification server,
// custom/power -> a dashboard button (power actions are in the dashboard).
PanelWindow {
    id: bar
    required property var modelData
    screen: modelData

    // "layer": "top", "position": "top", "height": 30, margin-top/left/right 6
    anchors { top: true; left: true; right: true }
    margins { top: 6; left: 6; right: 6 }
    implicitHeight: 30
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "waybar"

    function run(cmd) { Quickshell.execDetached(["sh", "-c", cmd]) }

    SystemClock { id: clock; precision: SystemClock.Minutes }

    // window#waybar (waybar had 0.92; 0.9 = sway's active_opacity, window-rules.py)
    Rectangle {
        anchors.fill: parent
        color: Qt.alpha(Style.bg, 0.9)
        border.width: 1
        border.color: Style.bgHl
        radius: 4
    }

    // tooltip { background @bg_dark; border 1px @gutter; radius 4 }  tooltip label { @fg }
    WbTooltip {
        id: tip
        bar: bar
        barScreenX: 6
        background: Style.bgDark
        borderColor: Style.gutter
        radius: 4
        textColor: Style.fg
        fontSize: Style.fontSize
        fontFamily: Style.font
    }

    // #custom-arch, #tray, #custom-keyboard, #custom-notification, #pulseaudio, #clock, #custom-power
    component Mod: WbModule {
        fontFamily: Style.font
        fontSize: Style.fontSize
        color: Style.fgDark
        radius: 3
        marginTop: 4
        marginBottom: 4
        paddingLeft: 7
        paddingRight: 7
    }
    // icon modules: font-size 15px; min-width 18px
    component IconMod: Mod {
        fontSize: Style.iconSize
        minContentWidth: 18
    }

    // ───────── modules-left: custom/arch, tray ─────────
    Row {
        id: left
        height: parent.height

        IconMod {   // "custom/arch"
            tip: tip
            text: "\u{F08C7}"
            marginLeft: 6
            tooltip: "Applications"
            pointer: true
            onPressed: b => { if (b === Qt.LeftButton) Shell.ShellState.launcherOpen = !Shell.ShellState.launcherOpen }
        }

    }

    // ───────── modules-center: hyprland/workspaces ─────────
    // #workspaces { margin 4px 0; padding 0 2px; background @bg_dark; radius 3px }
    Item {
        id: center
        x: Math.max(left.width, Math.min(Math.floor((bar.width - width) / 2), right.x - width))
        width: wsRow.implicitWidth + 4
        height: parent.height

        Rectangle {
            y: 4
            width: parent.width
            height: parent.height - 8
            radius: 3
            color: Style.bgDark

            Row {
                id: wsRow
                x: 2
                height: parent.height
                Repeater {
                    // "format": "{name}", "persistent-workspaces": { "*": 2 }, "sort-by-number": true
                    model: ScriptModel { values: WbWorkspaces.names(bar.screen, 2) }
                    delegate: Item {
                        id: btn
                        required property string modelData
                        readonly property var ws: WbWorkspaces.find(modelData)
                        readonly property bool active: !!ws && ws.active
                        readonly property bool urgent: !!ws && ws.urgent
                        readonly property bool empty: WbWorkspaces.isEmpty(ws)
                        readonly property int pad: active ? 14 : 6

                        // margin 2px 2px; padding 0 6px (active: 0 14px)
                        width: 2 + pad + label.implicitWidth + pad + 2
                        height: parent.height

                        Rectangle {
                            x: 2
                            y: 2
                            width: parent.width - 4
                            height: parent.height - 4
                            radius: 2
                            color: btn.urgent ? Style.red : btn.active ? Style.fgDark : Qt.alpha(Style.fgDark, 0)
                            Behavior on color { ColorAnimation { duration: 200; easing.type: Easing.OutQuad } }

                            WbText {
                                id: label
                                x: btn.pad
                                y: Math.floor((parent.height - implicitHeight) / 2)
                                text: btn.modelData
                                family: Style.font
                                pixelSize: Style.fontSize
                                bold: true          // adw-gtk3 button { font-weight: bold }
                                // later rules win: .urgent, .empty, .active
                                color: btn.urgent ? Style.bg : btn.empty ? Style.gutter : btn.active ? Style.bg : Style.comment
                            }
                        }

                        WbHover {
                            anchors.fill: parent
                            tip: tip
                            onPressed: m => { if (m.button === Qt.LeftButton) WbWorkspaces.activate(btn.modelData) }
                        }
                    }
                }
            }
        }
    }

    // ───────── modules-right: custom/keyboard, custom/notification, pulseaudio, clock, dashboard ─────────
    Row {
        id: right
        anchors.right: parent.right
        height: parent.height
        Mod {   // "tray": icon-size 14, spacing 6, ignore fcitx
            tip: tip
            visible: tray.count > 0 && Shell.Config.shows("tray")
            WbTray {
                id: tray
                bar: bar
                tip: tip
                iconSize: 14
                symbolicColor: Style.fgDark       // GTK paints symbolic icons in the label colour
                spacing: 10
                ignoreList: ["fcitx", "Fcitx", "Input Method"]
                attentionBackground: Style.red        // #tray > .needs-attention
            }
        }
        IconMod {   // "custom/keyboard" (scripts/keyboard.sh, interval 1)
            visible: Shell.Config.shows("keyboard")
            tip: tip
            text: WbKeyboard.alt === "ko" ? "\u{F05CA}" : "\u{F030C}"
            tooltip: WbKeyboard.tooltip
            pointer: true
            onPressed: b => { if (b === Qt.LeftButton) WbKeyboard.toggle() }
        }

        IconMod {   // "custom/notification" (dunst paused -> do not disturb)
            visible: Shell.Config.shows("notifications")
            tip: tip
            text: Shell.Notifs.dnd ? "\u{F009B}" : "\u{F009A}"
            tooltip: Shell.Notifs.dnd ? "Notifications paused" : "Notifications on · " + Shell.Notifs.count + " in history"
            pointer: true
            onPressed: b => {
                if (b === Qt.LeftButton) Shell.Notifs.dnd = !Shell.Notifs.dnd
                else if (b === Qt.RightButton) Shell.Notifs.popLatest()
            }
        }

        IconMod {   // "pulseaudio"
            visible: Shell.Config.shows("volume")
            tip: tip
            text: WbPulse.muted ? "\u{F075F}"
                : WbPulse.bluetooth ? "\u{F00B0}"
                : WbPulse.icon({ headphone: "\u{F02CB}", "default": ["\u{F057F}", "\u{F0580}", "\u{F057E}"] })
            tooltip: WbPulse.desc + " · " + WbPulse.volume + "%"
            pointer: true
            onPressed: b => {
                if (b === Qt.LeftButton) bar.run("pavucontrol")
                else if (b === Qt.RightButton) bar.run("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle")
            }
            onScrolled: d => WbPulse.change(5 * d)        // scroll-step 5
        }

        Mod {   // "clock": #clock { 13px bold; padding 0 9px }
            tip: tip
            property bool alt: false
            text: WbCalendar.format(clock.date, (alt ? "ddd dd MMM  " : "") + (Shell.Config.clock24 ? "HH:mm" : "h:mm AP"))
            bold: true
            paddingLeft: 9
            paddingRight: 9
            // "<tt><small>{calendar}</small></tt>", today "<b><u>{}</u></b>"
            tooltip: WbCalendar.lines(clock.date, Style.fontSize / 1.2, "monospace", true)
            pointer: true
            onPressed: b => { if (b === Qt.LeftButton) alt = !alt }
        }

        IconMod {   // settings window
            tip: tip
            text: "\u{F0493}"
            tooltip: "Settings"
            pointer: true
            onPressed: b => { if (b === Qt.LeftButton) Shell.ShellState.toggleSettings() }
        }

        IconMod {   // dashboard (was "custom/power"; same slot and style)
            tip: tip
            text: "\u{F056E}"
            marginRight: 6
            tooltip: "Dashboard"
            pointer: true
            onPressed: b => { if (b === Qt.LeftButton) Shell.ShellState.toggleDashboard() }
        }
    }
}
