pragma Singleton
import QtQuick
import Quickshell

// Colours of the Type-2 bar (Catppuccin Mocha)
Singleton {
    readonly property color bg: "#1e1e2e"        // base
    readonly property color bgDark: "#181825"    // mantle
    readonly property color bgHl: "#313244"      // surface0
    readonly property color fg: "#cdd6f4"        // text
    readonly property color fgDark: "#bac2de"    // subtext1
    readonly property color comment: "#6c7086"   // overlay0
    readonly property color gutter: "#45475a"    // surface1
    readonly property color red: "#f38ba8"

    readonly property string font: "JetBrainsMono Nerd Font"
    readonly property int fontSize: 13            // "*" rule — also wins over "#workspaces button { 11px }" on the label
    readonly property int iconSize: 15
}
