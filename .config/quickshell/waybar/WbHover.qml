import QtQuick

MouseArea {
    id: area
    property var tip: null
    property var tooltip: ""         // string ("\n" = new line) or list of lines, see WbTooltip
    property bool pointer: false

    hoverEnabled: true
    acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
    cursorShape: pointer ? Qt.PointingHandCursor : Qt.ArrowCursor

    onEntered: if (tip) tip.enter(area, mouseX, mouseY)
    onPositionChanged: if (tip) tip.move(area, mouseX, mouseY)
    onExited: if (tip) tip.leave(area)
    onPressed: if (tip) tip.leave(area)
    Component.onDestruction: if (tip) tip.leave(area)
}
