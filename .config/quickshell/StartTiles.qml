import QtQuick
import Quickshell
import Quickshell.Widgets

// The Start menu's tile area: groups of pinned apps, three medium tiles wide as in Windows 10.
// Drag tiles to rearrange them, right-click to resize or unpin.
Flickable {
    id: root
    property string selectedId: ""
    signal launched(var app)
    signal menuRequested(var app, var item, real mx, real my)

    readonly property int unit: 48          // a small tile; medium = 2 x 2 units
    readonly property int gap: 4
    readonly property int groupWidth: 6 * unit + 5 * gap
    readonly property int groupGap: 16
    readonly property int headerHeight: 32
    readonly property int columns: Math.max(1, Math.floor((width + groupGap) / (groupWidth + groupGap)))
    property string draggedId: ""

    readonly property var spans: ({ small: [1, 1], medium: [2, 2], wide: [4, 2], large: [4, 4] })
    function px(units) { return units * unit + (units - 1) * gap }

    // { tiles: { id: {x, y, w, h, size} }, ids, groups: [{ name, index, x, y, h }], height }
    readonly property var geo: {
        const tiles = {}, outGroups = []
        const bottoms = []
        for (let c = 0; c < columns; c++) bottoms.push(0)
        StartApps.groups.forEach((g, index) => {
            const pinned = g.tiles.filter(t => StartApps.byId[t.id])
            if (pinned.length === 0 && draggedId === "") return
            const col = bottoms.indexOf(Math.min.apply(null, bottoms))
            const gx = col * (groupWidth + groupGap), gy = bottoms[col]
            // first free spot, row by row; everything but small tiles sits on the 2-unit grid
            const used = {}
            let rowsUsed = 0
            for (const t of pinned) {
                const size = spans[t.size] ? t.size : "medium"
                const w = spans[size][0], h = spans[size][1], step = size === "small" ? 1 : 2
                let spot = null
                for (let r = 0; !spot; r += step)
                    for (let c = 0; c + w <= 6 && !spot; c += step) {
                        let free = true
                        for (let i = 0; i < h && free; i++) for (let j = 0; j < w && free; j++) free = !used[(r + i) + "," + (c + j)]
                        if (free) spot = [r, c]
                    }
                for (let i = 0; i < h; i++) for (let j = 0; j < w; j++) used[(spot[0] + i) + "," + (spot[1] + j)] = true
                rowsUsed = Math.max(rowsUsed, spot[0] + h)
                tiles[t.id] = { x: gx + spot[1] * (unit + gap), y: gy + headerHeight + spot[0] * (unit + gap), w: px(w), h: px(h), size: size }
            }
            const h = headerHeight + px(Math.max(rowsUsed, 2))
            outGroups.push({ name: g.name, index: index, x: gx, y: gy, h: h })
            bottoms[col] = gy + h + 12
        })
        return { tiles: tiles, ids: Object.keys(tiles).sort(), groups: outGroups, height: Math.max.apply(null, bottoms) }
    }

    // the closest tile in a direction, "" when there is none (keyboard)
    function neighbour(id, dx, dy) {
        const from = geo.tiles[id]
        if (!from) return ""
        let best = "", bestDist = Infinity
        for (const other of geo.ids) {
            const t = geo.tiles[other]
            const ax = t.x + t.w / 2 - from.x - from.w / 2, ay = t.y + t.h / 2 - from.y - from.h / 2
            const ahead = dx ? (dx > 0 ? t.x - from.x - from.w : from.x - t.x - t.w) : (dy > 0 ? t.y - from.y - from.h : from.y - t.y - t.h)
            if (other === id || ahead < 0) continue
            const d = ahead + 2 * Math.abs(dx ? ay : ax)
            if (d < bestDist) { bestDist = d; best = other }
        }
        return best
    }
    function firstTile() {
        let best = ""
        for (const id of geo.ids) {
            const t = geo.tiles[id], b = geo.tiles[best]
            if (!b || t.y < b.y || (t.y === b.y && t.x < b.x)) best = id
        }
        return best
    }
    onSelectedIdChanged: {
        const t = geo.tiles[selectedId]
        if (!t) return
        if (t.y - headerHeight < contentY) contentY = Math.max(0, t.y - headerHeight)
        else if (t.y + t.h > contentY + height) contentY = t.y + t.h - height
    }

    contentHeight: geo.height
    clip: true
    boundsBehavior: Flickable.StopAtBounds

    StyledText {
        visible: root.geo.ids.length === 0
        width: root.width
        topPadding: 8
        text: "Right-click an app and choose Pin to Start"
        color: MenuTheme.subtext
        wrapMode: Text.WordWrap
    }

    Repeater {
        model: root.geo.groups
        delegate: StyledText {
            required property var modelData
            x: modelData.x + 4
            y: modelData.y
            width: root.groupWidth - 4
            height: root.headerHeight
            text: modelData.name
            textFormat: Text.PlainText
            elide: Text.ElideRight
            color: MenuTheme.text
        }
    }

    Repeater {
        model: ScriptModel { values: root.geo.ids }
        delegate: Rectangle {
            id: tile
            required property string modelData
            readonly property var app: StartApps.byId[modelData] || null
            // keeps the last geometry while the tile is being removed
            property var spot: ({ x: 0, y: 0, w: 100, h: 100, size: "medium" })
            readonly property var live: root.geo.tiles[modelData]
            onLiveChanged: if (live) spot = live
            readonly property bool dragging: root.draggedId === modelData
            property real dragX: 0
            property real dragY: 0
            property bool ready: false
            Component.onCompleted: { if (live) spot = live; Qt.callLater(() => { tile.ready = true }) }

            x: dragging ? dragX : spot.x
            y: dragging ? dragY : spot.y
            z: dragging ? 2 : 0
            width: spot.w
            height: spot.h
            Behavior on x { enabled: tile.ready && !tile.dragging; NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
            Behavior on y { enabled: tile.ready && !tile.dragging; NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
            scale: dragging ? 1.04 : area.pressed ? 0.97 : 1
            Behavior on scale { NumberAnimation { duration: 90 } }
            opacity: dragging ? 0.9 : 1

            color: MenuTheme.surface

            IconImage {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: tile.spot.size === "small" ? 0 : -6
                implicitSize: tile.spot.size === "small" ? 24 : tile.spot.size === "large" ? 72 : 40
                source: tile.app ? StartApps.iconSource(tile.app.icon) : ""
            }
            StyledText {
                visible: tile.spot.size !== "small"
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: 8; rightMargin: 8; bottomMargin: 6 }
                text: tile.app ? tile.app.name : ""
                textFormat: Text.PlainText
                font.pixelSize: 11
                elide: Text.ElideRight
                color: MenuTheme.text
            }

            // Windows 10's outline on hover; accent for the keyboard selection
            Rectangle {
                anchors.fill: parent
                color: "transparent"
                border.width: 2
                border.color: root.selectedId === tile.modelData ? MenuTheme.accent : MenuTheme.overlay
                visible: root.selectedId === tile.modelData || area.containsMouse
            }

            MouseArea {
                id: area
                property real startX: 0
                property real startY: 0
                property string lastTarget: ""
                anchors.fill: parent
                hoverEnabled: true
                preventStealing: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onPressed: m => { startX = m.x; startY = m.y; lastTarget = "" }
                onPositionChanged: m => {
                    if (!(pressedButtons & Qt.LeftButton)) return
                    const p = mapToItem(root.contentItem, m.x, m.y)
                    if (!tile.dragging) {
                        if (Math.abs(m.x - startX) + Math.abs(m.y - startY) < 10) return
                        tile.dragX = tile.x
                        tile.dragY = tile.y
                        root.draggedId = tile.modelData
                    }
                    tile.dragX = p.x - startX
                    tile.dragY = p.y - startY
                    root.dragOver(tile.modelData, p.x, p.y, area)
                }
                onReleased: m => {
                    if (tile.dragging) root.draggedId = ""
                    else if (m.button === Qt.LeftButton && containsMouse) root.launched(tile.app)
                    else if (m.button === Qt.RightButton && containsMouse) root.menuRequested(tile.app, tile, m.x, m.y)
                }
                onCanceled: if (tile.dragging) root.draggedId = ""
            }
        }
    }

    // `area.lastTarget` stops a tile from swapping back and forth while the pointer stays over the same spot
    function dragOver(id, x, y, area) {
        let target = ""
        for (const other of geo.ids) {
            const t = geo.tiles[other]
            if (other !== id && x >= t.x && x < t.x + t.w && y >= t.y && y < t.y + t.h) target = other
        }
        if (target) {
            if (target !== area.lastTarget) { area.lastTarget = target; StartApps.move(id, target, -1) }
            return
        }
        const self = geo.tiles[id]
        if (self && x >= self.x && x < self.x + self.w && y >= self.y && y < self.y + self.h) { area.lastTarget = ""; return }
        // empty space of a group (or below it): to the end of that group
        let group = null
        for (const g of geo.groups) if (x >= g.x && x < g.x + groupWidth && y >= g.y && (!group || g.y > group.y)) group = g
        const key = group ? "group " + group.index : ""
        if (group && key !== area.lastTarget) StartApps.move(id, "", group.index)
        area.lastTarget = key
    }
}
