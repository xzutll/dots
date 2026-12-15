import QtQuick
import Quickshell
import Quickshell.Wayland

// Windows 10 style Start menu (replaces `rofi -show drun`): the A-Z app list; typing searches.
// Sits flush on the bar's start button: above the bottom bar (Type-1), below the top bar (Type-2).
//   qs ipc call startmenu toggle        SUPER+R, or the bars' Arch button
PanelWindow {
    id: win
    property var targetScreen: Quickshell.screens[0]
    property real progress: 0

    // keyboard state
    property int listIndex: -1                   // row in StartApps.rows
    property int resultIndex: 0
    property bool lettersOpen: false

    readonly property string query: (input.text + input.preeditText).trim()
    readonly property bool searching: query !== ""
    readonly property var results: StartApps.search(query)
    readonly property var result: results[Math.min(resultIndex, results.length - 1)] || null
    onQueryChanged: { resultIndex = 0; resultList.positionViewAtBeginning(); lettersOpen = false }

    function pickScreen() {
        const name = Compositor.focusedMonitorName
        const ss = Quickshell.screens
        for (let i = 0; i < ss.length; i++) if (ss[i].name === name) return ss[i]
        return ss[0]
    }
    function close() { ShellState.startOpen = false }
    function launch(app) { if (!app) return; close(); StartApps.launch(app) }

    // right-click: the app's own actions (New Window...), if it has any
    function appMenu(app, item, mx, my) {
        const p = item.mapToItem(flyout, mx, my)
        flyout.show(Array.from(app.actions).map(a => ({
            label: a.name, icon: "open_in_new", run: () => { win.close(); StartApps.exec(app, a.command) } })), p.x, p.y)
    }

    screen: targetScreen
    visible: false
    color: "transparent"
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-startmenu"
    WlrLayershell.keyboardFocus: ShellState.startOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    Connections {
        target: ShellState
        function onStartOpenChanged() {
            if (ShellState.startOpen) {
                win.targetScreen = win.pickScreen()
                input.clear()
                win.listIndex = -1
                win.lettersOpen = false
                flyout.close()
                appList.positionViewAtBeginning()
                win.visible = true
                closeAnim.stop()
                openAnim.restart()
                input.forceActiveFocus()
            } else {
                openAnim.stop()
                closeAnim.restart()
            }
        }
        function onStartSearch(text) { ShellState.startOpen = true; input.text = text }
    }

    NumberAnimation { id: openAnim; target: win; property: "progress"; to: 1; duration: 320; easing.type: Easing.OutCubic }
    NumberAnimation {
        id: closeAnim; target: win; property: "progress"; to: 0; duration: 140; easing.type: Easing.InCubic
        onFinished: if (!ShellState.startOpen) win.visible = false
    }

    // ───────── keyboard ─────────
    function nextAppRow(from, step) {
        const rows = StartApps.rows
        for (let i = from + step; i >= 0 && i < rows.length; i += step) if (rows[i].app) return i
        return from
    }
    function goBack() {
        if (flyout.open) flyout.close()
        else if (lettersOpen) lettersOpen = false
        else if (input.text !== "") input.clear()
        else close()
    }
    function handleKey(e) {
        const dy = e.key === Qt.Key_Down ? 1 : e.key === Qt.Key_Up ? -1 : 0
        const enter = e.key === Qt.Key_Return || e.key === Qt.Key_Enter
        const tab = e.key === Qt.Key_Tab
        if (e.key === Qt.Key_Escape) goBack()
        else if (searching) {
            if (enter) launch(result)
            else if (dy || tab) {
                resultIndex = Math.max(0, Math.min(results.length - 1, resultIndex + (tab ? 1 : dy)))
                resultList.positionViewAtIndex(resultIndex, ListView.Contain)
            } else return                       // left / right move the text cursor
        } else if (enter) {
            if (listIndex >= 0) launch(StartApps.rows[listIndex].app)
        } else if (dy) {
            lettersOpen = false
            listIndex = nextAppRow(listIndex, dy)
            appList.positionViewAtIndex(listIndex, ListView.Contain)
        } else return
        e.accepted = true
    }

    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; onPressed: win.close() }

    // clips the panel at the bar's edge while it slides out from behind it
    Item {
        id: stage
        readonly property string bar: Config.barVisible ? Config.barType : ""
        readonly property bool fromTop: bar === "Type-2"
        // bar geometry (see TypeN/Bar.qml): Type-1 bottom, 40px, full width; Type-2 top, 6px margins, 30px high
        y: fromTop ? 6 + 30 + 6 : 0
        width: parent.width
        height: parent.height - y - (bar === "Type-1" ? 40 : 0)
        clip: true

        Rectangle {
            id: panel
            readonly property int listWidth: 270
            x: stage.fromTop ? 6 : 0
            width: Math.min(listWidth, stage.width - 2 * x)
            height: Math.min(660, stage.height - 20)
            y: (stage.fromTop ? 0 : stage.height - height) + (stage.fromTop ? -1 : 1) * (1 - win.progress) * 80
            opacity: Math.min(1, win.progress * 1.5)
            color: MenuTheme.bgAlpha

            MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }   // clicks inside don't close it

            // ════════════ app list ════════════
            Item {
                id: listPane
                width: panel.listWidth
                anchors { top: parent.top; bottom: parent.bottom }
                anchors.topMargin: stage.fromTop ? searchBox.height : 0
                anchors.bottomMargin: stage.fromTop ? 0 : searchBox.height
                visible: !win.searching

                ListView {
                    id: appList
                    anchors { fill: parent; topMargin: 8; bottomMargin: 8 }
                    visible: !win.lettersOpen
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    model: StartApps.rows
                    delegate: Item {
                        id: row
                        required property var modelData
                        required property int index
                        width: appList.width - 10
                        height: 36

                        StartRow {
                            anchors.fill: parent
                            visible: !!row.modelData.app
                            app: row.modelData.app || null
                            selected: win.listIndex === row.index
                            onLaunched: win.launch(app)
                            onMenuRequested: (mx, my) => win.appMenu(app, this, mx, my)
                        }
                        Rectangle {
                            anchors.fill: parent
                            visible: !row.modelData.app
                            color: headerArea.containsMouse && row.modelData.letter ? MenuTheme.surface : "transparent"
                            StyledText {
                                anchors { left: parent.left; leftMargin: 12; verticalCenter: parent.verticalCenter }
                                text: row.modelData.header || ""
                                color: MenuTheme.text
                            }
                            MouseArea {
                                id: headerArea
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: if (row.modelData.letter) win.lettersOpen = true
                            }
                        }
                    }
                }
                Rectangle {   // scroll position
                    visible: appList.visible && appList.visibleArea.heightRatio < 1
                    anchors.right: parent.right
                    anchors.rightMargin: 2
                    y: appList.y + appList.visibleArea.yPosition * appList.height
                    width: 2
                    height: appList.visibleArea.heightRatio * appList.height
                    color: MenuTheme.overlay
                }

                // click a letter header to jump (Windows 10's alphabet grid)
                Grid {
                    anchors.centerIn: parent
                    visible: win.lettersOpen
                    columns: 4
                    spacing: 4
                    Repeater {
                        model: "#ABCDEFGHIJKLMNOPQRSTUVWXYZ".split("")
                        delegate: Rectangle {
                            id: cell
                            required property string modelData
                            readonly property int target: StartApps.rows.findIndex(r => r.letter === modelData)
                            width: 48
                            height: 48
                            color: cellArea.containsMouse && target >= 0 ? MenuTheme.surface : "transparent"
                            StyledText {
                                anchors.centerIn: parent
                                text: cell.modelData
                                font.pixelSize: 16
                                color: cell.target >= 0 ? MenuTheme.text : MenuTheme.overlay
                            }
                            MouseArea {
                                id: cellArea
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: {
                                    win.lettersOpen = false
                                    if (cell.target >= 0) appList.positionViewAtIndex(cell.target, ListView.Beginning)
                                }
                            }
                        }
                    }
                }
            }

            // ════════════ search results ════════════
            Item {
                id: searchPane
                anchors { left: parent.left; right: parent.right; top: listPane.top; bottom: listPane.bottom }
                visible: win.searching

                StyledText {
                    visible: win.results.length === 0
                    x: 12
                    y: 18
                    text: "No apps match \"" + win.query + "\""
                    textFormat: Text.PlainText
                    color: MenuTheme.subtext
                }

                ListView {
                    id: resultList
                    anchors { top: parent.top; bottom: parent.bottom; left: parent.left; topMargin: 8; bottomMargin: 8 }
                    width: parent.width
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    model: win.results
                    delegate: Column {
                        id: hit
                        required property var modelData
                        required property int index
                        width: resultList.width
                        StyledText {
                            visible: hit.index < 2
                            leftPadding: 12
                            height: 32
                            text: hit.index === 0 ? "Best match" : "Apps"
                            font.bold: true
                            color: MenuTheme.text
                        }
                        StartRow {
                            width: parent.width
                            implicitHeight: hit.index === 0 ? 60 : 36
                            iconSize: hit.index === 0 ? 36 : 24
                            sub: hit.index === 0 ? "App" : ""
                            app: hit.modelData
                            selected: win.resultIndex === hit.index
                            onLaunched: win.launch(app)
                            onMenuRequested: (mx, my) => win.appMenu(app, this, mx, my)
                        }
                    }
                }
            }

            // ════════════ search box, on the bar's side ════════════
            Rectangle {
                id: searchBox
                y: stage.fromTop ? 0 : parent.height - height
                width: parent.width
                height: 40
                color: MenuTheme.surface

                Icon {
                    id: searchIcon
                    x: 12
                    anchors.verticalCenter: parent.verticalCenter
                    text: "search"
                    size: 18
                    color: MenuTheme.subtext
                }
                TextInput {
                    id: input
                    anchors { left: searchIcon.right; leftMargin: 10; right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
                    font.family: MenuTheme.font
                    font.pixelSize: 13
                    color: MenuTheme.text
                    selectionColor: MenuTheme.accent
                    selectedTextColor: MenuTheme.bg
                    clip: true
                    focus: true
                    Keys.onPressed: e => win.handleKey(e)

                    StyledText {
                        visible: !input.text && !input.preeditText
                        anchors.verticalCenter: parent.verticalCenter
                        leftPadding: 2
                        text: "Type here to search"
                        color: MenuTheme.subtext
                    }
                }
            }
        }
    }

    StartFlyout { id: flyout; anchors.fill: parent }
}
