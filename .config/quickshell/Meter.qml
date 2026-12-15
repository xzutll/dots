import QtQuick

// One line gauge for the dashboard:  LABEL  [=====-----]  VALUE
Item {
    id: root
    property real value: 0                         // 0..1
    property string label
    property string valueText: Math.round(value * 100) + "%"

    implicitHeight: 20

    property real shown: value
    Behavior on shown { NumberAnimation { duration: 600; easing.type: Easing.OutCubic } }

    StyledText {
        id: name
        width: 44
        anchors.verticalCenter: parent.verticalCenter
        text: root.label
        font.pixelSize: 12
        color: MenuTheme.subtext
    }

    Rectangle {
        id: track
        anchors { left: name.right; right: val.left; rightMargin: 10; verticalCenter: parent.verticalCenter }
        height: 6
        radius: MenuTheme.radius
        color: MenuTheme.surface
        Rectangle {
            height: parent.height
            radius: parent.radius
            width: parent.width * Math.max(0, Math.min(1, root.shown))
            color: MenuTheme.accent
        }
    }

    StyledText {
        id: val
        width: 74
        anchors { right: parent.right; verticalCenter: parent.verticalCenter }
        horizontalAlignment: Text.AlignRight
        text: root.valueText
        font.pixelSize: 12
    }
}
