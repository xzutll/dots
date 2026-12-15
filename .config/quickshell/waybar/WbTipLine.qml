import QtQuick

// One line of a tooltip: segments that may differ in size/font (Pango <big>, <tt><small>),
// laid out on a common baseline like a Pango line.
Item {
    id: root
    property var segments: []
    property real defaultSize: 12
    property string defaultFamily: "JetBrainsMono Nerd Font"
    property color defaultColor: "white"
    property bool shadow: false

    readonly property int lineAscent: {
        let a = 0
        for (let i = 0; i < rep.count; i++) { const it = rep.itemAt(i); if (it) a = Math.max(a, it.ascentPx) }
        return a
    }
    readonly property int lineDescent: {
        let d = 0
        for (let i = 0; i < rep.count; i++) { const it = rep.itemAt(i); if (it) d = Math.max(d, it.descentPx) }
        return d
    }

    implicitWidth: row.implicitWidth
    implicitHeight: lineAscent + lineDescent

    Row {
        id: row
        Repeater {
            id: rep
            model: root.segments
            delegate: Item {
                id: seg
                required property var modelData
                readonly property int ascentPx: txt.ascentPx
                readonly property int descentPx: txt.descentPx
                implicitWidth: txt.implicitWidth
                implicitHeight: root.implicitHeight

                WbText {
                    // text-shadow: 0 1px black
                    visible: root.shadow
                    x: 0
                    y: root.lineAscent - txt.ascentPx + 1
                    text: txt.text
                    family: txt.family
                    pixelSize: txt.pixelSize
                    bold: txt.bold
                    underline: txt.underline
                    color: "black"
                }
                WbText {
                    id: txt
                    y: root.lineAscent - ascentPx
                    text: seg.modelData.text || ""
                    family: seg.modelData.family || root.defaultFamily
                    pixelSize: seg.modelData.size || root.defaultSize
                    bold: !!seg.modelData.bold
                    underline: !!seg.modelData.underline
                    color: seg.modelData.color || root.defaultColor
                }
            }
        }
    }
}
