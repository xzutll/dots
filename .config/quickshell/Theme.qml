pragma Singleton
import QtQuick
import Quickshell

// 색/폰트/크기는 전부 여기서 바꾸면 됨 (기본: Catppuccin Mocha)
Singleton {
    readonly property color bg: "#11111b"
    readonly property color bgAlpha: "#E611111B"
    readonly property color surface: "#1e1e2e"
    readonly property color surface2: "#313244"
    readonly property color overlay: "#45475a"
    readonly property color text: "#cdd6f4"
    readonly property color subtext: "#a6adc8"
    readonly property color accent: "#cba6f7"   // mauve
    readonly property color accent2: "#89b4fa"  // blue
    readonly property color teal: "#94e2d5"
    readonly property color green: "#a6e3a1"
    readonly property color yellow: "#f9e2af"
    readonly property color peach: "#fab387"
    readonly property color red: "#f38ba8"
    readonly property color borderSoft: "#40cba6f7"

    readonly property string font: "JetBrainsMono Nerd Font"
    readonly property string iconFont: "Material Symbols Rounded"

    readonly property int barHeight: 40
    readonly property int barMargin: 8
    readonly property int radius: 14

    readonly property int animFast: 160
    readonly property int animMed: 320
}
