import QtQuick

Rectangle {
    id: root
    property string icon
    property int size: 17
    property color iconColor: MenuTheme.text
    signal clicked()

    implicitWidth: 28
    implicitHeight: 28
    radius: MenuTheme.radius
    color: area.containsMouse ? MenuTheme.surface2 : "transparent"
    Behavior on color { ColorAnimation { duration: MenuTheme.animFast } }

    Icon {
        anchors.centerIn: parent
        text: root.icon
        size: root.size
        color: root.iconColor
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
