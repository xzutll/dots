import QtQuick

// Text laid out the way GTK/Pango does it with hinted metrics (waybar's default):
//  - every glyph advance is rounded to a whole pixel,
//  - the line box is ceil(ascent) + ceil(descent) of the fonts used (FreeType rounds them up),
//  - CJK falls back to fontconfig's choice, and spaces/digits/punctuation after
//    CJK stay in that font (Pango keeps the current font while it covers the character).
// Qt's own layout uses fractional advances, which made every module 1-3 px wider than in waybar.
Item {
    id: root
    property string text: ""
    property string family: "JetBrainsMono Nerd Font"
    property real pixelSize: 12          // may be fractional (<big>/<small> scale by 1.2)
    property bool bold: false
    property bool italic: false
    property bool underline: false
    property color color: "white"

    FontMetrics {
        id: fm
        font.family: root.family
        font.pointSize: root.pixelSize * 0.75    // 96 dpi: lets the size be fractional
        font.bold: root.bold
        font.italic: root.italic
    }
    readonly property string cjkFamily: WbFonts.cjk(root.family)
    FontMetrics {
        id: fmCjk
        font.family: root.cjkFamily || root.family
        font.pointSize: root.pixelSize * 0.75
        font.bold: root.bold
        font.italic: root.italic
    }
    // Qt draws fractional pixel sizes (Pango <big> = 14.4px) at the nearest whole size;
    // lay the glyphs out with the real size, as Pango does
    readonly property real sizeScale: root.pixelSize / Math.max(1, Math.round(root.pixelSize))
    readonly property real scaleCjk: sizeScale

    // split by code point (Array.from splits astral glyphs like U+F08C7 into two halves here)
    readonly property var glyphs: root.text.match(/[\uD800-\uDBFF][\uDC00-\uDFFF]|[\s\S]/g) || []

    function isCjk(g) {
        const c = g.codePointAt(0)
        return (c >= 0x1100 && c <= 0x11FF) || (c >= 0x2E80 && c <= 0x9FFF) || (c >= 0xA960 && c <= 0xA97F)
            || (c >= 0xAC00 && c <= 0xD7FF) || (c >= 0xF900 && c <= 0xFAFF) || (c >= 0xFE30 && c <= 0xFE4F)
            || (c >= 0xFF00 && c <= 0xFFEF) || (c >= 0x20000 && c <= 0x3FFFF)
    }
    // Unicode "Common" script within ASCII/Latin-1: whitespace, digits, punctuation, symbols
    function isCommon(g) {
        const c = g.codePointAt(0)
        return c < 0x250 && !/[A-Za-zÀ-ɏ]/.test(g)
    }

    // per glyph: [useCjkFont, x]
    readonly property var layout: {
        const out = []
        let x = 0, cur = false, any = false
        for (let i = 0; i < glyphs.length; i++) {
            const g = glyphs[i]
            const cjk = cjkFamily !== "" && (isCjk(g) || (cur && isCommon(g)))
            cur = cjk
            if (cjk) any = true
            out.push({ cjk: cjk, x: x })
            x += Math.round((cjk ? fmCjk : fm).advanceWidth(g) * (cjk ? scaleCjk : sizeScale))
        }
        return { glyphs: out, width: x, cjk: any }
    }

    readonly property int ascentPx: Math.max(Math.ceil(fm.ascent * sizeScale), layout.cjk ? Math.ceil(fmCjk.ascent * scaleCjk) : 0)
    readonly property int descentPx: Math.max(Math.ceil(fm.descent * sizeScale), layout.cjk ? Math.ceil(fmCjk.descent * scaleCjk) : 0)

    implicitWidth: layout.width
    implicitHeight: ascentPx + descentPx

    Repeater {
        model: root.glyphs.length
        delegate: Text {
            required property int index
            readonly property var info: root.layout.glyphs[index] || ({ cjk: false, x: 0 })
            readonly property var metrics: info.cjk ? fmCjk : fm
            x: info.x
            y: root.ascentPx - metrics.ascent          // shared baseline on a whole pixel
            text: root.glyphs[index]
            font: metrics.font
            color: root.color
            textFormat: Text.PlainText
            renderType: Text.NativeRendering
        }
    }

    Rectangle {
        visible: root.underline && root.text !== ""
        x: 0
        y: root.ascentPx + 1
        width: root.implicitWidth
        height: 1
        color: root.color
    }
}
