import QtQuick
import Quickshell.Widgets

// One app in the launcher: icon, name and description
Rectangle {
    id: root
    required property var modelData
    signal launched()

    height: 57
    radius: 16
    color: Qt.alpha(MenuTheme.text, area.pressed ? 0.12 : area.containsMouse ? 0.08 : 0)
    Behavior on color { ColorAnimation { duration: 200 } }

    IconImage {
        id: icon
        anchors { left: parent.left; leftMargin: 12; verticalCenter: parent.verticalCenter }
        implicitSize: 33
        source: root.modelData ? Apps.iconSource(root.modelData.icon) : ""
    }
    Column {
        anchors { left: icon.right; leftMargin: 12; right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
        spacing: 2
        StyledText {
            width: parent.width
            text: root.modelData ? root.modelData.name : ""
            textFormat: Text.PlainText
            font.pixelSize: 14
            elide: Text.ElideRight
            color: MenuTheme.text
        }
        StyledText {
            width: parent.width
            text: root.modelData ? root.modelData.comment || root.modelData.genericName || root.modelData.name : ""
            textFormat: Text.PlainText
            font.pixelSize: 12
            elide: Text.ElideRight
            color: MenuTheme.subtext
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.launched()
    }
}
