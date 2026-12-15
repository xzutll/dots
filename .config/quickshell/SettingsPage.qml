import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Widgets

// "Bar & Wallpaper" page of the dashboard (layout from ~/Pictures/wejfiowejfscs.png):
// small tabs (Wallpaper, Bar) under the dashboard's menu line, then the tab's content.
//   Wallpaper: thumbnails of ~/.config/sway/Wallpaper; click = awww img + saved to
//              ~/.local/state/quickshell/wallpaper (the startup lines of sway and Hyprland read it)
//   Bar:       names only; saved by Config.qml
ColumnLayout {
    id: root
    property string tab: "wallpaper"            // "wallpaper" | "bar"
    property var walls: []
    property string current: ""

    readonly property string wallDir: Quickshell.env("HOME") + "/.config/sway/Wallpaper"
    readonly property string wallState: Quickshell.env("HOME") + "/.local/state/quickshell/wallpaper"

    spacing: 10

    function rescan() { scan.running = true }

    function setWallpaper(path) {
        current = path
        // same transition as the login lines in ~/.config/sway/config and ~/.config/hypr/hyprland.lua
        Quickshell.execDetached(["awww", "img", path, "--transition-type", "grow", "--transition-pos", "center",
                                 "--transition-duration", "2", "--transition-fps", "165"])
        // $1-current: link that Hyprland's lock screen uses as its background (hyprlock.conf)
        Quickshell.execDetached(["sh", "-c", 'mkdir -p "$(dirname "$1")" && printf %s "$2" > "$1" && ln -sfn "$2" "$1-current"', "sh", wallState, path])
    }

    // qs ipc call settings wallpaper /path/to/image  (same as clicking a thumbnail)
    Connections {
        target: ShellState
        function onWallpaperRequested(path) { root.setWallpaper(path) }
    }

    onVisibleChanged: if (visible) rescan()

    // image files (natural sort) + the wallpaper awww is showing now
    Process {
        id: scan
        command: ["sh", "-c",
            'find "$1" -maxdepth 1 -type f \\( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" -o -iname "*.gif" -o -iname "*.bmp" \\) | sort -V; echo ---; awww query 2>/dev/null',
            "sh", root.wallDir]
        stdout: StdioCollector {
            onStreamFinished: {
                const parts = text.split("---\n")
                root.walls = (parts[0] || "").split("\n").filter(l => l !== "")
                const m = (parts[1] || "").match(/image: (.+)$/m)
                if (m) root.current = m[1].trim()
            }
        }
    }

    // ── small tabs ──
    Row {
        spacing: 6

        Repeater {
            model: [{ id: "wallpaper", label: "Wallpaper" }, { id: "bar", label: "Bar" }]
            delegate: Rectangle {
                id: tabChip
                required property var modelData
                readonly property bool active: root.tab === modelData.id
                width: tabText.implicitWidth + 20
                height: 24
                radius: MenuTheme.radius
                color: active ? MenuTheme.surface : tabArea.containsMouse ? Qt.alpha(MenuTheme.surface, 0.5) : "transparent"
                border.width: active ? 0 : 1
                border.color: MenuTheme.surface
                Behavior on color { ColorAnimation { duration: MenuTheme.animFast } }

                StyledText {
                    id: tabText
                    anchors.centerIn: parent
                    text: tabChip.modelData.label
                    font.pixelSize: 12
                    font.bold: tabChip.active
                    color: tabChip.active ? MenuTheme.text : MenuTheme.subtext
                }

                MouseArea {
                    id: tabArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.tab = tabChip.modelData.id
                }
            }
        }
    }

    // ── Wallpaper: thumbnails ──
    Section {
        Layout.fillWidth: true
        visible: root.tab === "wallpaper"

        Column {
            id: wallCol
            width: parent.width
            spacing: 8

            RowLayout {
                width: parent.width
                spacing: 8
                Icon { text: "folder"; size: 15; color: MenuTheme.subtext }
                StyledText {
                    Layout.fillWidth: true
                    text: "~/.config/sway/Wallpaper"
                    font.pixelSize: 11
                    color: MenuTheme.subtext
                    elide: Text.ElideRight
                }
                IconButton { icon: "refresh"; onClicked: root.rescan() }
            }

            StyledText {
                visible: root.walls.length === 0
                text: "No images in ~/.config/sway/Wallpaper"
                font.pixelSize: 12
                color: MenuTheme.subtext
            }

            Grid {
                id: grid
                columns: 4
                spacing: 8
                readonly property real cellW: Math.floor((wallCol.width - spacing * (columns - 1)) / columns)

                Repeater {
                    model: root.walls
                    delegate: Item {
                        id: thumb
                        required property string modelData
                        readonly property bool selected: modelData === root.current
                        width: grid.cellW
                        height: Math.round(grid.cellW * 9 / 16)

                        ClippingRectangle {
                            anchors.fill: parent
                            radius: MenuTheme.radius
                            color: MenuTheme.surface
                            Icon { anchors.centerIn: parent; text: "image"; size: 26; color: MenuTheme.overlay; visible: img.status !== Image.Ready }
                            Image {
                                id: img
                                anchors.fill: parent
                                source: "file://" + thumb.modelData
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                                sourceSize.width: 480
                            }
                        }

                        // selected: accent frame + check; hover: light frame
                        Rectangle {
                            anchors.fill: parent
                            radius: MenuTheme.radius
                            color: "transparent"
                            border.width: thumb.selected || area.containsMouse ? 2 : 0
                            border.color: thumb.selected ? MenuTheme.accent : MenuTheme.surface2
                        }
                        Rectangle {
                            visible: thumb.selected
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
                            onClicked: if (!thumb.selected) root.setWallpaper(thumb.modelData)
                        }
                    }
                }
            }
        }
    }

    // ── Bar: names only ──
    Section {
        Layout.fillWidth: true
        visible: root.tab === "bar"

        Row {
            id: barRow
            width: parent.width
            spacing: 6

            Repeater {
                model: Config.barTypes
                delegate: Rectangle {
                    id: chip
                    required property string modelData
                    readonly property bool active: Config.barType === modelData
                    width: Math.floor((barRow.width - barRow.spacing * (Config.barTypes.length - 1)) / Config.barTypes.length)
                    height: 34
                    radius: MenuTheme.radius
                    color: active ? MenuTheme.accent : chipArea.containsMouse ? MenuTheme.surface2 : MenuTheme.surface
                    Behavior on color { ColorAnimation { duration: MenuTheme.animFast } }

                    StyledText {
                        anchors.centerIn: parent
                        text: chip.modelData
                        font.pixelSize: 12
                        font.bold: true
                        color: chip.active ? MenuTheme.bg : MenuTheme.text
                    }

                    MouseArea {
                        id: chipArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Config.barType = chip.modelData
                    }
                }
            }
        }
    }
}
