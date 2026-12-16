pragma Singleton
import QtQuick
import Quickshell

// Palette for the dashboard and notification popups only (the bars keep their own colours).
// Based on the Type-1 bar (Catppuccin Mocha): one background, one chip colour,
// two text shades and a single accent (lavender, the bar clock's colour).
Singleton {
    readonly property color bg: "#1e1e2e"          // @bar-bg
    readonly property color bgAlpha: "#E61E1E2E"     // 0.9 = active_opacity in hypr/modules/appearance.lua
    readonly property color surface: "#313244"     // @mod-bg: chips, tiles, tracks
    readonly property color surface2: "#45475a"    // hover
    readonly property color overlay: "#585b70"     // faint icons
    readonly property color text: "#cdd6f4"
    readonly property color subtext: "#9399b2"
    readonly property color accent: "#b4befe"      // lavender — the only accent

    readonly property string font: "JetBrainsMono Nerd Font"
    readonly property string iconFont: "Material Symbols Rounded"

    readonly property int barHeight: 40
    readonly property int barMargin: 8
    readonly property int radius: 3               // the bar's module radius
    readonly property int radiusCard: 6

    readonly property int animFast: 160
    readonly property int animMed: 320
}
