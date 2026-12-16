import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.waybar
import qs as Shell

// Based on ~/.config/hypr/waybar/Type-1 (config.jsonc + style.css).
// hyprland/workspaces -> Hyprland or sway workspaces (Compositor.qml).
// Changed from the waybar original: no sway/window title; the clock sits in the centre and shows
// the time with the English date + weekday (the dashboard opens from the right-end button);
// a notification module was added;
// modules-right reordered to tray, keyboard (from Type-2), cpu, memory, network, pulseaudio, notification, settings, dashboard
// (the power button became a dashboard button; power actions are in the dashboard).
PanelWindow {
    id: bar
    required property var modelData
    screen: modelData

    // "position": "bottom", "height": 40, no "layer" (waybar default: bottom)
    anchors { bottom: true; left: true; right: true }
    implicitHeight: 40
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.namespace: "waybar"

    function run(cmd) { Quickshell.execDetached(["sh", "-c", cmd]) }

    SystemClock { id: clock; precision: SystemClock.Minutes }

    // window#waybar { alpha(@bar-bg, 0.6) }  +  window#waybar > box { alpha(@bar-bg, 0.9) } gave 0.96;
    // the box layer is 0.75 now so the two together are 0.9 = sway's active_opacity (window-rules.py)
    Rectangle { anchors.fill: parent; color: Qt.alpha(Style.barBg, 0.6) }
    Rectangle { anchors.fill: parent; color: Qt.alpha(Style.barBg, 0.75) }

    WbTooltip { id: tip; bar: bar; above: true; fontSize: Style.fontSize; fontFamily: Style.font }

    // #clock, #cpu, #memory, #network, #pulseaudio, #tray, #custom-power
    component Mod: WbModule {
        fontFamily: Style.font
        fontSize: Style.fontSize
        color: Style.text
        background: Style.modBg
        radius: 3
        marginTop: 4
        marginBottom: 4
        paddingLeft: 8
        paddingRight: 8
    }

    // ───────── modules-left: custom/rofi, custom/separator, hyprland/workspaces ─────────
    Row {
        id: left
        height: parent.height
        spacing: 6

        Mod {
            tip: tip   // "custom/rofi" -> launcher (Launcher.qml)
            text: "\u{F08C7}"
            fontSize: 14
            color: Style.blue
            marginTop: 5; marginBottom: 5; marginLeft: 6
            paddingLeft: 6; paddingRight: 10
            pointer: true
            onPressed: b => { if (b === Qt.LeftButton) Shell.ShellState.launcherOpen = !Shell.ShellState.launcherOpen }
        }

        WbModule {   // "custom/separator"
            text: "|"
            fontFamily: Style.font
            fontSize: Style.fontSize
            color: Qt.alpha(Style.text, 0.4)
            marginTop: 2; marginBottom: 2
        }

        Mod {   // "hyprland/workspaces": "{icon}", active/default "" — boxed like the other modules
            tip: tip
            // the outer dots sit 8px from the box edges, like the text in the other modules
            // (measured on screen: the 12px bold dot is drawn 11px wide, 6px into a 23px
            // button); the buttons' own padding 0 5 0 2 / min-width 16 is unchanged
            paddingLeft: 2
            paddingRight: 2
            Repeater {
                model: ScriptModel { values: WbWorkspaces.names(bar.screen, 0) }
                delegate: Item {
                    id: btn
                    required property string modelData
                    readonly property var ws: WbWorkspaces.find(modelData)
                    readonly property bool active: !!ws && ws.active
                    readonly property bool urgent: !!ws && ws.urgent

                    // padding 0 5 0 2, margin 4 0, theme min-width 16
                    width: 2 + Math.max(glyph.implicitWidth, 16) + 5
                    height: bar.height - 8

                    WbText {
                        id: glyph
                        x: 2 + Math.floor((Math.max(implicitWidth, 16) - implicitWidth) / 2)
                        y: Math.floor((parent.height - implicitHeight) / 2)
                        text: "\u{F111}"
                        family: Style.font
                        pixelSize: Style.fontSize
                        bold: true
                        // urgent @alert, current workspace blue, hover dimmed grey (waybar's :hover dimmed
                        // it to @mod-bg, invisible on the box now), others the theme's button colour
                        color: btn.urgent ? Style.alert : btn.active ? Style.blue
                            : area.containsMouse ? Qt.alpha(Style.text, 0.45) : Style.buttonFg
                        Behavior on color { ColorAnimation { duration: 200; easing.type: Easing.OutQuad } }
                    }

                    WbHover {
                        id: area
                        anchors.fill: parent
                        tip: tip
                        onPressed: m => { if (m.button === Qt.LeftButton) WbWorkspaces.activate(btn.modelData) }
                    }
                }
            }
        }
    }

    // ───────── modules-center: clock — time and English date side by side (hover: calendar) ─────────
    Mod {
        id: clockMod
        tip: tip   // "clock"
        x: Math.max(left.width + 6, Math.min(Math.floor((bar.width - width) / 2), right.x - 6 - width))
        width: implicitWidth
        text: WbCalendar.format(clock.date, (Shell.Config.clock24 ? "HH:mm" : "h:mm AP") + "  ddd, MMM d")
        color: Style.lavender
        // "<big>{:%Y %B}</big>\n<tt><small>{calendar}</small></tt>"
        tooltip: [[{ text: WbCalendar.format(clock.date, "yyyy MMMM"), size: Style.fontSize * 1.2 }]]
            .concat(WbCalendar.lines(clock.date, Style.fontSize / 1.2, "monospace", false))
    }

    // ───────── modules-right: tray, keyboard, cpu, memory, network, pulseaudio, notification, settings, dashboard ─────────
    Row {
        id: right
        anchors.right: parent.right
        height: parent.height
        spacing: 6

        Mod {
            tip: tip   // "tray": spacing 10
            visible: tray.count > 0 && Shell.Config.shows("tray")
            // the icons are drawn 1px inside their 16px square: 9px visual gaps like the text modules
            paddingLeft: 7
            // fcitx is left out: the keyboard module below shows the input language (as in Type-2)
            WbTray { id: tray; bar: bar; tip: tip; spacing: 10; iconSize: 16; menuAbove: true; symbolicColor: Style.text
                     ignoreList: ["fcitx", "Fcitx", "Input Method"] }
        }

        Mod {
            tip: tip   // keyboard language: Type-2's "custom/keyboard" (WbKeyboard, fcitx5-remote)
            visible: Shell.Config.shows("keyboard")
            text: WbKeyboard.alt === "ko" ? "\u{F05CA}" : "\u{F030C}"
            color: Style.lavender
            // the glyph's ink runs 3-4px past its advance: 9px visual gaps like the text modules
            paddingLeft: 9
            paddingRight: 12
            tooltip: WbKeyboard.tooltip
            pointer: true
            onPressed: b => { if (b === Qt.LeftButton) WbKeyboard.toggle() }
        }

        Mod {
            tip: tip   // "cpu"
            visible: Shell.Config.shows("cpu")
            text: WbCpu.usage + "% CPU"
            color: Style.green
            pointer: true
            onPressed: b => { if (b === Qt.LeftButton) bar.run("kitty btop") }
        }

        Mod {
            tip: tip   // "memory"
            visible: Shell.Config.shows("memory")
            text: WbMemory.percentage + "% RAM"
            color: Style.blue
            tooltip: WbMemory.used.toFixed(1) + "GiB used"
            pointer: true
            onPressed: b => { if (b === Qt.LeftButton) bar.run("kitty btop") }
        }

        Mod {
            tip: tip   // "network"
            visible: Shell.Config.shows("network")
            property bool alt: false
            text: alt ? WbNetwork.ifname + ": " + WbNetwork.ipaddr + "/" + WbNetwork.cidr
                : WbNetwork.state === "wifi" ? WbNetwork.essid + " (" + WbNetwork.signalStrength + "%) \u{F1EB}"
                : WbNetwork.state === "ethernet" ? "\u{F1EB} "
                : WbNetwork.state === "linked" ? WbNetwork.ifname + " (No IP) \u{F0297}"
                : "Disconnected \u{26A0}"
            color: Style.pink
            paddingRight: 6
            tooltip: WbNetwork.ifname + " via " + WbNetwork.gwaddr + " \u{F0297}"
            pointer: true
            onPressed: b => { if (b === Qt.LeftButton) alt = !alt }
        }

        Mod {
            tip: tip   // "pulseaudio"
            visible: Shell.Config.shows("volume")
            readonly property string src: WbPulse.sourceMuted ? "\u{F131}" : WbPulse.sourceVolume + "% \u{F130}"
            readonly property string icon: WbPulse.icon({ headphone: "\u{F025}", "default": ["\u{F026}", "\u{F027}", "\u{F028}"] })
            text: WbPulse.bluetooth
                ? (WbPulse.muted ? "\u{F0176} " + icon + " " + src : WbPulse.volume + "% " + icon + " " + src)
                : (WbPulse.muted ? "\u{F0176} " + src : "VOL " + WbPulse.volume + "%")
            color: Style.yellow
            tooltip: WbPulse.desc
            pointer: true
            onPressed: b => { if (b === Qt.LeftButton) bar.run("pavucontrol") }
            onScrolled: d => WbPulse.change(d)                 // scroll-step 1
        }

        Mod {
            tip: tip   // notifications (Quickshell's server): left click dashboard, right click do-not-disturb
            visible: Shell.Config.shows("notifications")
            text: Shell.Notifs.dnd ? "\u{F009B}"
                : Shell.Notifs.count > 0 ? "\u{F009A} " + Shell.Notifs.count : "\u{F009A}"
            color: Style.peach
            tooltip: Shell.Notifs.dnd ? "Notifications paused" : Shell.Notifs.count + " notifications"
            pointer: true
            onPressed: b => {
                if (b === Qt.LeftButton) Shell.ShellState.toggleDashboard()
                else if (b === Qt.RightButton) Shell.Notifs.dnd = !Shell.Notifs.dnd
            }
        }

        Mod {
            tip: tip   // settings window
            text: "\u{F0493}"
            color: Style.lavender
            paddingLeft: 8; paddingRight: 11
            tooltip: "Settings"
            pointer: true
            onPressed: b => { if (b === Qt.LeftButton) Shell.ShellState.toggleSettings() }
        }

        Mod {
            tip: tip   // dashboard (was "custom/power"; same slot and style)
            text: "\u{F056E}"
            color: Style.red
            paddingLeft: 8; paddingRight: 11
            marginRight: 4
            tooltip: "Dashboard"
            pointer: true
            onPressed: b => { if (b === Qt.LeftButton) Shell.ShellState.toggleDashboard() }
        }
    }
}
