import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.SystemTray

// waybar "tray": passive items hidden, left click = Activate, middle = SecondaryActivate,
// right click = menu, scroll = Scroll. Tooltip = the item's tooltip title (or title).
Row {
    id: root
    property var bar
    property var tip: null
    property int iconSize: 16
    property var ignoreList: []
    property bool showPassive: false
    property color attentionBackground: "transparent"
    property bool menuAbove: false
    // GTK paints "-symbolic" icons in the label colour (e.g. fcitx's input-keyboard-symbolic in
    // English mode); Qt draws them as-is (near black), so repaint them in this colour
    property color symbolicColor: "white"

    readonly property var items: SystemTray.items.values.filter(i =>
        (root.showPassive || i.status !== Status.Passive)
        && root.ignoreList.indexOf(i.id) === -1 && root.ignoreList.indexOf(i.title) === -1)
    readonly property int count: items.length

    Repeater {
        model: ScriptModel { values: root.items }
        delegate: Rectangle {
            id: item
            required property SystemTrayItem modelData
            width: root.iconSize
            height: root.iconSize
            color: modelData.status === Status.NeedsAttention ? root.attentionBackground : "transparent"
            readonly property bool symbolic: item.modelData.icon.indexOf("-symbolic") !== -1

            IconImage {
                id: icon
                anchors.fill: parent
                implicitSize: root.iconSize
                visible: !item.symbolic
                layer.enabled: item.symbolic
                source: {
                    let icon = item.modelData.icon
                    if (icon.includes("?path=")) {
                        const split = icon.split("?path=")
                        icon = `file://${split[1]}/${split[0].slice(split[0].lastIndexOf("/") + 1)}`
                    }
                    return icon
                }
            }

            // symbolic icons: keep the icon's alpha, lift it to white, then tint it with symbolicColor
            MultiEffect {
                anchors.fill: parent
                visible: item.symbolic
                source: icon
                brightness: 1.0
                colorization: 1.0
                colorizationColor: root.symbolicColor
            }

            WbHover {
                anchors.fill: parent
                tip: root.tip
                tooltip: {
                    const t = item.modelData.tooltipTitle || item.modelData.title || ""
                    const d = item.modelData.tooltipDescription || ""
                    return d ? t + "\n" + d : t
                }
                onPressed: m => {
                    const d = item.modelData
                    if (m.button === Qt.LeftButton && !d.onlyMenu) d.activate()
                    else if (m.button === Qt.MiddleButton) d.secondaryActivate()
                    else if (d.hasMenu) {
                        const p = item.mapToItem(null, 0, root.menuAbove ? 0 : item.height)
                        d.display(root.bar, p.x, p.y)
                    }
                }
                onWheel: w => item.modelData.scroll(w.angleDelta.y / 120, false)
            }
        }
    }
}
