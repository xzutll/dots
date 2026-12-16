pragma Singleton
import QtQuick
import Quickshell

// Colours of the Type-1 bar (Catppuccin Mocha)
Singleton {
    readonly property color barBg: "#1e1e2e"       // @bar-bg
    readonly property color modBg: "#313244"       // @mod-bg
    readonly property color alert: "#f38ba8"
    readonly property color text: "#cdd6f4"
    readonly property color red: "#f38ba8"
    readonly property color yellow: "#f9e2af"
    readonly property color green: "#a6e3a1"
    readonly property color blue: "#89b4fa"
    readonly property color lavender: "#b4befe"
    readonly property color pink: "#f5c2e7"
    readonly property color peach: "#fab387"

    readonly property color buttonFg: "white"      // adw-gtk3-dark button color (workspaces)

    readonly property string font: "JetBrainsMono Nerd Font"
    readonly property int fontSize: 12
}
