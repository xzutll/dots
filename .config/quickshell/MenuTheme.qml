pragma Singleton
import QtQuick
import Quickshell

Singleton {
    readonly property color bg: "#1e1e2e"
    readonly property color bgAlpha: "#E61E1E2E"     // 0.9, same as active_opacity in hypr/modules/appearance.lua
    readonly property color surface: "#313244"
    readonly property color surface2: "#45475a"
    readonly property color overlay: "#585b70"
    readonly property color text: "#cdd6f4"
    readonly property color subtext: "#9399b2"
    readonly property color accent: "#b4befe"

    readonly property string font: "JetBrainsMono Nerd Font"
    readonly property string iconFont: "Material Symbols Rounded"

    readonly property int barHeight: 40
    readonly property int barMargin: 8
    readonly property int radius: 3
    readonly property int radiusCard: 6

    readonly property int animFast: 160
    readonly property int animMed: 320
}
