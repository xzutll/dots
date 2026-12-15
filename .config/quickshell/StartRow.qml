import QtQuick
import Quickshell.Widgets

// One app in the Start menu's list and search results
Rectangle {
    id: root
    property var app: null
    property bool selected: false
    property int iconSize: 24
    property string sub: ""
    signal launched()
    signal menuRequested(real mx, real my)

    implicitHeight: 36
    color: area.pressed ? MenuTheme.surface2 : selected || area.containsMouse ? MenuTheme.surface : "transparent"

    Rectangle {   // keyboard selection
        visible: root.selected
        width: 3
        height: parent.height
        color: MenuTheme.accent
    }

    IconImage {
        id: icon
        anchors { left: parent.left; leftMargin: 12; verticalCenter: parent.verticalCenter }
        implicitSize: root.iconSize
        source: root.app ? StartApps.iconSource(root.app.icon) : ""
    }
    Column {
        anchors { left: icon.right; leftMargin: 12; right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
        spacing: 2
        StyledText {
            width: parent.width
            text: root.app ? root.app.name : ""
            textFormat: Text.PlainText
            elide: Text.ElideRight
            color: MenuTheme.text
        }
        StyledText {
            width: parent.width
            visible: root.sub !== ""
            text: root.sub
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
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: m => { if (m.button === Qt.LeftButton) root.launched(); else root.menuRequested(m.x, m.y) }
    }
}
