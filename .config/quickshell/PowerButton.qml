import QtQuick
import Quickshell

// Safety: the first click arms the button (accent + check mark), a second click within 2.5 s runs it
Rectangle {
    id: root
    property string icon
    property var command: []
    property bool needConfirm: true
    property bool danger: false
    property bool armed: false
    signal activated()                  // used instead of `command` when command is empty

    implicitWidth: 32
    implicitHeight: 32
    radius: MenuTheme.radius
    color: armed ? MenuTheme.accent : area.containsMouse ? MenuTheme.surface2 : MenuTheme.surface
    Behavior on color { ColorAnimation { duration: MenuTheme.animFast } }

    Icon {
        anchors.centerIn: parent
        text: root.armed ? "check" : root.icon
        size: 17
        color: root.armed ? MenuTheme.bg : MenuTheme.text
    }

    Timer { id: disarm; interval: 2500; onTriggered: root.armed = false }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            if (root.needConfirm && !root.armed) { root.armed = true; disarm.restart(); return }
            root.armed = false
            if (root.command.length === 0) { root.activated(); return }
            ShellState.dashboardOpen = false
            Quickshell.execDetached(root.command)
        }
    }
}
