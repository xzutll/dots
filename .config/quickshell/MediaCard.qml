import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets

// Now playing: cover + title + progress + controls (flat, no blurred backdrop)
Rectangle {
    id: root
    readonly property var player: Media.active
    readonly property real frac: player && player.length > 0 ? Math.min(1, player.position / player.length) : 0

    implicitHeight: 120
    radius: MenuTheme.radius
    color: Qt.alpha(MenuTheme.surface, 0.35)

    Column {
        anchors.centerIn: parent
        visible: root.player === null
        spacing: 4
        Icon { anchors.horizontalCenter: parent.horizontalCenter; text: "music_off"; size: 28; color: MenuTheme.overlay }
        StyledText { text: "Nothing playing"; font.pixelSize: 12; color: MenuTheme.subtext }
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 12
        visible: root.player !== null

        ClippingRectangle {
            Layout.preferredWidth: 96
            Layout.preferredHeight: 96
            radius: MenuTheme.radius
            color: MenuTheme.surface
            Icon { anchors.centerIn: parent; text: "music_note"; size: 34; color: MenuTheme.subtext; visible: art.status !== Image.Ready }
            Image {
                id: art
                anchors.fill: parent
                source: root.player ? (root.player.trackArtUrl || "") : ""
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 1

            StyledText {
                Layout.fillWidth: true
                text: root.player ? (root.player.trackTitle || "Untitled") : ""
                font.pixelSize: 13
                font.bold: true
                elide: Text.ElideRight
            }
            StyledText {
                Layout.fillWidth: true
                text: root.player ? (root.player.trackArtist || root.player.identity || "") : ""
                font.pixelSize: 12
                color: MenuTheme.subtext
                elide: Text.ElideRight
            }

            Item { Layout.fillHeight: true }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 4
                radius: 2
                color: MenuTheme.surface
                Rectangle {
                    height: parent.height
                    radius: 2
                    width: parent.width * root.frac
                    color: MenuTheme.accent
                    Behavior on width { NumberAnimation { duration: 900; easing.type: Easing.Linear } }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                StyledText { text: Media.fmt(root.player ? root.player.position : 0); font.pixelSize: 11; color: MenuTheme.subtext }
                Item { Layout.fillWidth: true }
                Row {
                    spacing: 6
                    IconButton { anchors.verticalCenter: parent.verticalCenter; icon: "skip_previous"; size: 20; onClicked: root.player.previous() }
                    Rectangle {
                        width: 30; height: 30; radius: MenuTheme.radius
                        color: playArea.containsMouse ? Qt.lighter(MenuTheme.accent, 1.08) : MenuTheme.accent
                        Icon {
                            anchors.centerIn: parent
                            text: root.player && root.player.isPlaying ? "pause" : "play_arrow"
                            size: 20; fill: 1; color: MenuTheme.bg
                        }
                        MouseArea { id: playArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.player.togglePlaying() }
                    }
                    IconButton { anchors.verticalCenter: parent.verticalCenter; icon: "skip_next"; size: 20; onClicked: root.player.next() }
                }
                Item { Layout.fillWidth: true }
                StyledText { text: Media.fmt(root.player ? root.player.length : 0); font.pixelSize: 11; color: MenuTheme.subtext }
            }
        }
    }
}
