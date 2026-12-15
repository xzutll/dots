import QtQuick

// Flat slider (drag / click / wheel): chip-coloured track, accent fill
Item {
    id: root
    property real value: 0
    property string icon
    property bool dim: false
    signal moved(real v)

    implicitHeight: 28

    Rectangle {
        anchors.fill: parent
        radius: MenuTheme.radius
        color: MenuTheme.surface

        Rectangle {
            height: parent.height
            radius: MenuTheme.radius
            width: Math.max(32, parent.width * Math.min(1, root.value))
            color: root.dim ? MenuTheme.overlay : MenuTheme.accent
            Behavior on width { enabled: !drag.pressed; NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
            Behavior on color { ColorAnimation { duration: MenuTheme.animFast } }
        }

        Icon {
            anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter }
            text: root.icon
            size: 16
            fill: 1
            color: MenuTheme.bg
        }

        StyledText {
            anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
            text: Math.round(root.value * 100) + "%"
            font.pixelSize: 12
            font.bold: true
            color: root.value > 0.9 ? MenuTheme.bg : MenuTheme.subtext
        }
    }

    MouseArea {
        id: drag
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        function set(x) { root.moved(Math.max(0, Math.min(1, x / width))) }
        onPressed: m => set(m.x)
        onPositionChanged: m => { if (pressed) set(m.x) }
        onWheel: w => root.moved(Math.max(0, Math.min(1, root.value + (w.angleDelta.y > 0 ? 0.05 : -0.05))))
    }
}
