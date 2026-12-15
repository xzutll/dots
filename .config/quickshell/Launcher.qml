import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland

// App launcher in the style of Caelestia (github.com/caelestia-dots/shell, modules/launcher):
// grows out of the bottom edge in the middle of the screen, joined to it by inverted corners.
// With the Type-1 bar that edge is the top of the bar, which has the same colour.
// Sizes and animation curves follow Caelestia's tokens; colours are MenuTheme's (Catppuccin Mocha).
//   qs ipc call launcher toggle        SUPER+R, or the bars' Arch button
PanelWindow {
    id: win
    property var targetScreen: Quickshell.screens[0]
    property bool open: false
    property real offset: open ? 0 : 1           // 0 = shown, 1 = below the edge; overshoots a little

    readonly property int padding: 16
    readonly property int maxShown: 7

    readonly property string query: (input.text + input.preeditText).trim()
    readonly property var results: Apps.search(query)

    function pickScreen() {
        const name = Compositor.focusedMonitorName
        const ss = Quickshell.screens
        for (let i = 0; i < ss.length; i++) if (ss[i].name === name) return ss[i]
        return ss[0]
    }
    function close() { ShellState.launcherOpen = false }
    function launch(app) { if (!app) return; close(); Apps.launch(app) }

    screen: targetScreen
    visible: open || offset < 1
    color: "transparent"
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-launcher"
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    // Caelestia's "expressive default spatial" (movement) and "default effects" (opacity) curves
    component SpatialAnim: NumberAnimation { duration: 500; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.38, 1.21, 0.22, 1, 1, 1] }
    component EffectAnim: NumberAnimation { duration: 200; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.34, 0.8, 0.34, 1, 1, 1] }

    Behavior on offset { SpatialAnim {} }
    onVisibleChanged: if (!visible) input.clear()

    Connections {
        target: ShellState
        function onLauncherOpenChanged() {
            if (ShellState.launcherOpen) {
                input.clear()
                list.currentIndex = 0
                list.positionViewAtBeginning()
                win.targetScreen = win.pickScreen()
                input.forceActiveFocus()
            }
            win.open = ShellState.launcherOpen
        }
        function onLauncherSearch(text) { ShellState.launcherOpen = true; input.text = text }
    }

    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; onPressed: win.close() }

    // everything above the edge the panel comes out of; clips the part that is still below it
    Item {
        id: stage
        width: parent.width
        height: parent.height - (Config.barVisible && Config.barType === "Type-1" ? 40 : 0)
        clip: true

        Shape {
            id: shape
            readonly property real l: panel.x
            readonly property real r: panel.x + panel.width
            readonly property real t: Math.min(panel.y, b)
            readonly property real b: stage.height
            readonly property real corner: Math.min(28, (b - t) / 2)
            readonly property real flare: Math.min(25, (b - t) / 2)

            anchors.fill: parent
            opacity: panel.opacity
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                strokeWidth: -1
                fillColor: MenuTheme.bgAlpha
                startX: shape.l - shape.flare; startY: shape.b
                PathArc { x: shape.l; y: shape.b - shape.flare; radiusX: shape.flare; radiusY: shape.flare; direction: PathArc.Counterclockwise }
                PathLine { x: shape.l; y: shape.t + shape.corner }
                PathArc { x: shape.l + shape.corner; y: shape.t; radiusX: shape.corner; radiusY: shape.corner }
                PathLine { x: shape.r - shape.corner; y: shape.t }
                PathArc { x: shape.r; y: shape.t + shape.corner; radiusX: shape.corner; radiusY: shape.corner }
                PathLine { x: shape.r; y: shape.b - shape.flare }
                PathArc { x: shape.r + shape.flare; y: shape.b; radiusX: shape.flare; radiusY: shape.flare; direction: PathArc.Counterclockwise }
                PathLine { x: shape.l - shape.flare; y: shape.b }
            }
        }

        Item {
            id: panel
            width: Math.min(600 + win.padding * 2, stage.width - 60)
            height: win.padding + listBox.height + win.padding + searchBar.height + 8
            x: Math.round((stage.width - width) / 2)
            y: stage.height - height + (height + 5) * win.offset
            opacity: Math.max(0, Math.min(1, 1 - win.offset))

            MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }   // clicks inside don't close it

            Item {
                id: listBox
                readonly property int shown: Math.min(win.maxShown, win.results.length)
                anchors { left: parent.left; right: parent.right; top: parent.top; margins: win.padding }
                height: Math.min(shown > 0 ? shown * 65 - 8 : 90, stage.height - searchBar.height - win.padding * 4)
                clip: true
                Behavior on height { enabled: win.open; SpatialAnim {} }

                ListView {
                    id: list
                    anchors.fill: parent
                    spacing: 8
                    boundsBehavior: Flickable.StopAtBounds
                    model: ScriptModel {
                        values: win.results
                        onValuesChanged: list.currentIndex = 0
                    }
                    delegate: LauncherItem {
                        width: list.width
                        onLaunched: win.launch(modelData)
                    }

                    preferredHighlightBegin: 0
                    preferredHighlightEnd: height
                    highlightRangeMode: ListView.ApplyRange
                    highlightFollowsCurrentItem: false
                    highlight: Rectangle {
                        radius: 16
                        color: Qt.alpha(MenuTheme.text, 0.08)
                        y: list.currentItem ? list.currentItem.y : 0
                        width: list.width
                        height: list.currentItem ? list.currentItem.height : 0
                        Behavior on y { SpatialAnim {} }
                    }

                    add: Transition { EffectAnim { property: "opacity"; from: 0; to: 1 } }
                    remove: Transition { EffectAnim { property: "opacity"; from: 1; to: 0 } }
                    move: Transition { SpatialAnim { property: "y" } EffectAnim { property: "opacity"; to: 1 } }
                    displaced: Transition { SpatialAnim { property: "y" } EffectAnim { property: "opacity"; to: 1 } }
                }

                Row {   // nothing found
                    readonly property bool shown: win.results.length === 0
                    anchors.centerIn: parent
                    spacing: 12
                    opacity: shown ? 1 : 0
                    scale: shown ? 1 : 0.5
                    Behavior on opacity { EffectAnim {} }
                    Behavior on scale { SpatialAnim {} }
                    Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "manage_search"
                        size: 40
                        color: MenuTheme.subtext
                    }
                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 2
                        StyledText { text: "No results"; font.pixelSize: 15; font.bold: true; color: MenuTheme.subtext }
                        StyledText { text: "Try searching for something else"; color: MenuTheme.subtext }
                    }
                }
            }

            Rectangle {   // scroll position, in the padding beside the list
                visible: list.visibleArea.heightRatio < 1
                x: parent.width - 9
                y: listBox.y + list.visibleArea.yPosition * listBox.height
                width: 3
                height: list.visibleArea.heightRatio * listBox.height
                radius: 1.5
                color: MenuTheme.overlay
            }

            Rectangle {
                id: searchBar
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: win.padding; rightMargin: win.padding; bottomMargin: 8 }
                height: 46
                radius: height / 2
                color: MenuTheme.surface

                Icon {
                    id: searchIcon
                    anchors { left: parent.left; leftMargin: 16; verticalCenter: parent.verticalCenter }
                    text: "search"
                    size: 20
                    color: MenuTheme.subtext
                }
                TextInput {
                    id: input
                    anchors { left: searchIcon.right; leftMargin: 12; right: clear.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
                    font.family: MenuTheme.font
                    font.pixelSize: 14
                    color: MenuTheme.text
                    selectionColor: MenuTheme.accent
                    selectedTextColor: MenuTheme.bg
                    clip: true
                    focus: true

                    Keys.onPressed: e => {
                        if (e.key === Qt.Key_Escape) win.close()
                        else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) win.launch(win.results[list.currentIndex])
                        else if (e.key === Qt.Key_Down || e.key === Qt.Key_Tab) list.incrementCurrentIndex()
                        else if (e.key === Qt.Key_Up || e.key === Qt.Key_Backtab) list.decrementCurrentIndex()
                        else return
                        e.accepted = true
                    }

                    StyledText {
                        anchors.verticalCenter: parent.verticalCenter
                        leftPadding: 2
                        text: "Search apps"
                        font.pixelSize: 14
                        color: MenuTheme.subtext
                        opacity: input.text || input.preeditText ? 0 : 1
                        Behavior on opacity { EffectAnim {} }
                    }
                }
                Icon {
                    id: clear
                    anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
                    text: "close"
                    size: 20
                    color: MenuTheme.subtext
                    opacity: input.text ? 1 : 0
                    Behavior on opacity { EffectAnim {} }
                    MouseArea {
                        anchors { fill: parent; margins: -8 }
                        enabled: input.text !== ""
                        cursorShape: Qt.PointingHandCursor
                        onClicked: input.clear()
                    }
                }
            }
        }
    }
}
