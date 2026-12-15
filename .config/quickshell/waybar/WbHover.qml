import QtQuick

// Pointer handling shared by modules, workspace buttons and tray icons:
// hover state, GTK-style tooltip (via WbTooltip) and press events.
MouseArea {
    id: area
    property var tip: null           // WbTooltip of the bar, or null
    property var tooltip: ""         // string ("\n" = new line) or list of lines, see WbTooltip
    property bool pointer: false     // waybar shows a hand cursor on modules with click actions

    hoverEnabled: true
    acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
    cursorShape: pointer ? Qt.PointingHandCursor : Qt.ArrowCursor

    onEntered: if (tip) tip.enter(area, mouseX, mouseY)
    onPositionChanged: if (tip) tip.move(area, mouseX, mouseY)
    onExited: if (tip) tip.leave(area)
    onPressed: if (tip) tip.leave(area)          // GTK hides the tooltip on click
    Component.onDestruction: if (tip) tip.leave(area)
}
