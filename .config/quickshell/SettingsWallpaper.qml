import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets

// Settings > Wallpaper: thumbnails of ~/.config/hypr/Wallpaper, a click sets one (Wallpapers.qml)
ColumnLayout {
    spacing: 10

    RowLayout {
        Layout.fillWidth: true
        spacing: 8
        Icon { text: "folder"; size: 15; color: MenuTheme.subtext }
        StyledText {
            Layout.fillWidth: true
            text: Wallpapers.dir.replace(Wallpapers.home, "~")
            font.pixelSize: 11
            color: MenuTheme.subtext
            elide: Text.ElideRight
        }
        IconButton { icon: "refresh"; onClicked: Wallpapers.rescan() }
    }

    GridView {
        id: grid
        readonly property int columns: 3
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.rightMargin: -8          // the gap after the last column
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        cellWidth: Math.floor(width / columns)
        cellHeight: Math.round((cellWidth - 8) * 9 / 16) + 8
        model: Wallpapers.list

        StyledText {
            visible: grid.count === 0
            text: "No images in this folder"
            font.pixelSize: 12
            color: MenuTheme.subtext
        }

        delegate: Item {
            id: cell
            required property string modelData
            readonly property bool selected: modelData === Wallpapers.current
            width: grid.cellWidth
            height: grid.cellHeight

            Item {
                id: thumb
                width: parent.width - 8
                height: parent.height - 8

                ClippingRectangle {
                    anchors.fill: parent
                    radius: MenuTheme.radius
                    color: MenuTheme.surface
                    Icon { anchors.centerIn: parent; text: "image"; size: 26; color: MenuTheme.overlay; visible: img.status !== Image.Ready }
                    Image {
                        id: img
                        anchors.fill: parent
                        source: "file://" + cell.modelData
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        cache: false
                        sourceSize.width: 480
                    }
                }

                // selected: accent frame + check; hover: light frame
                Rectangle {
                    anchors.fill: parent
                    radius: MenuTheme.radius
                    color: "transparent"
                    border.width: cell.selected || area.containsMouse ? 2 : 0
                    border.color: cell.selected ? MenuTheme.accent : MenuTheme.surface2
                }
                Rectangle {
                    visible: cell.selected
                    anchors { top: parent.top; right: parent.right; margins: 6 }
                    width: 20; height: 20
                    radius: MenuTheme.radius
                    color: MenuTheme.accent
                    Icon { anchors.centerIn: parent; text: "check"; size: 15; color: MenuTheme.bg }
                }

                MouseArea {
                    id: area
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: if (!cell.selected) Wallpapers.set(cell.modelData)
                }
            }
        }
    }
}
