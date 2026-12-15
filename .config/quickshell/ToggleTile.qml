import QtQuick

// Quick toggle: flat chip like the bar's modules; on = accent fill
Rectangle {
    id: root
    property string icon
    property string label
    property string sub: ""
    property bool active: false
    signal toggled()

    implicitHeight: 48
    radius: MenuTheme.radius
    color: active ? MenuTheme.accent : area.containsMouse ? MenuTheme.surface2 : MenuTheme.surface
    Behavior on color { ColorAnimation { duration: MenuTheme.animFast } }

    Row {
        anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter }
        spacing: 9

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            text: root.icon
            size: 19
            fill: root.active ? 1 : 0
            color: root.active ? MenuTheme.bg : MenuTheme.text
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 0
            StyledText {
                text: root.label
                font.pixelSize: 12
                font.bold: true
                color: root.active ? MenuTheme.bg : MenuTheme.text
            }
            StyledText {
                visible: text !== ""
                text: root.sub
                width: root.width - 48
                elide: Text.ElideRight
                font.pixelSize: 11
                color: root.active ? Qt.alpha(MenuTheme.bg, 0.75) : MenuTheme.subtext
            }
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled()
    }
}
