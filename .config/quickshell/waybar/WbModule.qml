import QtQuick

// One waybar module, sized like a GTK widget:
//   margin -> background/border-box -> padding -> content (min-width) -> label centred.
// CSS lengths are given already truncated to whole pixels, as GTK 3 does (5.87px -> 5).
// Put child items inside to replace the text label (tray, workspace buttons...).
Item {
    id: root

    property string text: ""
    property string fontFamily: "JetBrainsMono Nerd Font"
    property real fontSize: 12
    property bool bold: false
    property bool italic: false
    property color color: "white"
    property color background: "transparent"
    property real radius: 0

    property int marginTop: 0
    property int marginBottom: 0
    property int marginLeft: 0
    property int marginRight: 0
    property int paddingLeft: 0
    property int paddingRight: 0
    property int minContentWidth: 0

    // CSS :hover overrides (null = unchanged)
    property var hoverColor: null
    property var hoverBackground: null
    // box-shadow: inset 0 -Npx <color>
    property int insetShadow: 0
    property color insetShadowColor: "white"

    property var tip: null
    property var tooltip: ""
    property bool pointer: false

    signal pressed(int button)
    signal scrolled(int direction)        // +1 up, -1 down

    readonly property bool hovered: hover.containsMouse
    default property alias content: slot.data

    readonly property bool custom: slot.children.length > 0
    readonly property int contentWidth: Math.max(custom ? slot.implicitWidth : label.implicitWidth, minContentWidth)

    implicitWidth: marginLeft + paddingLeft + contentWidth + paddingRight + marginRight
    implicitHeight: parent ? parent.height : 0
    height: implicitHeight

    // below the box so child items (tray icons, workspace buttons) get their own events
    WbHover {
        id: hover
        anchors.fill: parent
        tip: root.tip
        tooltip: root.tooltip
        pointer: root.pointer
        onPressed: m => root.pressed(m.button)
        onWheel: w => { if (w.angleDelta.y !== 0) root.scrolled(w.angleDelta.y > 0 ? 1 : -1) }
    }

    Rectangle {
        id: box
        x: root.marginLeft
        y: root.marginTop
        width: root.paddingLeft + root.contentWidth + root.paddingRight
        height: root.height - root.marginTop - root.marginBottom
        radius: root.radius
        color: root.hovered && root.hoverBackground !== null ? root.hoverBackground : root.background

        Rectangle {
            visible: root.insetShadow > 0
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
            height: root.insetShadow
            color: root.insetShadowColor
        }

        WbText {
            id: label
            visible: !root.custom
            x: root.paddingLeft + Math.floor((root.contentWidth - implicitWidth) / 2)
            y: Math.floor((box.height - implicitHeight) / 2)
            text: root.text
            family: root.fontFamily
            pixelSize: root.fontSize
            bold: root.bold
            italic: root.italic
            color: root.hovered && root.hoverColor !== null ? root.hoverColor : root.color
        }

        Row {
            id: slot
            x: root.paddingLeft + Math.floor((root.contentWidth - implicitWidth) / 2)
            y: Math.floor((box.height - implicitHeight) / 2)
        }
    }

}
