pragma Singleton
import QtQuick
import Quickshell

// StyledText, Icon 의 기본 색과 폰트 (Catppuccin Mocha)
Singleton {
    readonly property color text: "#cdd6f4"
    readonly property string font: "JetBrainsMono Nerd Font"
    readonly property string iconFont: "Material Symbols Rounded"
}
