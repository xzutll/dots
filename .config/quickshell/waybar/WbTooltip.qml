import QtQuick
import Quickshell

// GTK 3 tooltip as waybar shows it: appears 500 ms after the pointer rests on a
// widget (immediately when moving from one tooltip to the next), centred on the
// pointer, 5 px below a top bar / 5 px above a bottom bar.
//
// A tooltip is either a string ("\n" separates lines) or a list of lines, each a
// list of segments { text, size, family, bold, underline, color }.
PopupWindow {
    id: tip

    required property var bar            // the PanelWindow
    property bool above: false           // bottom bar: show above the pointer
    property int barScreenX: 0           // bar's left edge on the screen (its left margin)

    // look (defaults: adw-gtk3-dark "tooltip" rules)
    property color background: Qt.rgba(0, 0, 0, 0.8)
    property color borderColor: Qt.rgba(1, 1, 1, 0.1)
    property real radius: 9
    property color textColor: "white"
    property bool textShadow: true       // text-shadow: 0 1px black
    property real fontSize: 12
    property string fontFamily: "JetBrainsMono Nerd Font"

    property Item owner: null
    property real px: 0
    property real py: 0
    property double hiddenAt: 0

    readonly property var lines: {
        const t = owner ? owner.tooltip : ""
        if (!t) return []
        if (typeof t === "string") return t.split("\n").map(l => [{ text: l }])
        return t
    }

    function enter(item, x, y) {
        const p = item.mapToItem(null, x, y)
        owner = item
        px = p.x
        py = p.y
        visible = false
        show.interval = Date.now() - hiddenAt < 500 ? 60 : 500
        show.restart()
    }
    function move(item, x, y) {
        if (owner !== item || visible) return
        const p = item.mapToItem(null, x, y)
        px = p.x
        py = p.y
    }
    function leave(item) {
        if (owner !== item) return
        show.stop()
        if (visible) hiddenAt = Date.now()
        visible = false
        owner = null
    }

    Timer {
        id: show
        onTriggered: if (tip.owner && tip.lines.length > 0) tip.visible = true
    }

    readonly property real screenWidth: bar.screen ? bar.screen.width : 1920
    anchor.window: bar
    anchor.rect.x: Math.round(Math.max(10 + body.width / 2, Math.min(barScreenX + px, screenWidth - 10 - body.width / 2)) - barScreenX)
    anchor.rect.y: above ? -5 : bar.height + 5
    anchor.rect.width: 1
    anchor.rect.height: 1
    anchor.edges: Edges.Top
    anchor.gravity: above ? Edges.Top : Edges.Bottom
    anchor.adjustment: PopupAdjustment.None

    implicitWidth: body.width
    implicitHeight: body.height
    color: "transparent"
    visible: false

    Rectangle {
        id: body
        width: col.implicitWidth + 28
        height: col.implicitHeight + 28
        radius: tip.radius
        color: tip.background
        border.width: 1
        border.color: tip.borderColor

        Column {
            id: col
            x: 14
            y: 14
            Repeater {
                model: tip.lines
                delegate: WbTipLine {
                    required property var modelData
                    segments: modelData
                    defaultSize: tip.fontSize
                    defaultFamily: tip.fontFamily
                    defaultColor: tip.textColor
                    shadow: tip.textShadow
                }
            }
        }
    }
}
