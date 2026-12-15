import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets

// Windows 10 style Start menu (replaces `rofi -show drun`): rail | app list | tiles; typing searches.
// Sits flush on the bar's start button: above the bottom bar (Type-1), below the top bar (Type-2).
//   qs ipc call startmenu toggle        SUPER+R, or the bars' Arch button
PanelWindow {
    id: win
    property var targetScreen: Quickshell.screens[0]
    property real progress: 0

    // keyboard state
    property string zone: "list"                 // "list" | "tiles"
    property int listIndex: -1                   // row in StartApps.rows
    property string tileId: ""
    property int resultIndex: 0
    property bool railOpen: false
    property bool lettersOpen: false

    readonly property string query: (input.text + input.preeditText).trim()
    readonly property bool searching: query !== ""
    readonly property var results: StartApps.search(query)
    readonly property var result: results[Math.min(resultIndex, results.length - 1)] || null
    onQueryChanged: { resultIndex = 0; resultList.positionViewAtBeginning(); lettersOpen = false; railOpen = false }

    function pickScreen() {
        const name = Compositor.focusedMonitorName
        const ss = Quickshell.screens
        for (let i = 0; i < ss.length; i++) if (ss[i].name === name) return ss[i]
        return ss[0]
    }
    function close() { ShellState.startOpen = false }
    function launch(app) { if (!app) return; close(); StartApps.launch(app) }
    function run(cmd) { close(); Quickshell.execDetached(cmd) }

    function appMenu(app, item, mx, my) {
        const size = StartApps.sizeOf(app.id)
        const items = []
        for (const a of Array.from(app.actions))
            items.push({ label: a.name, icon: "open_in_new", run: () => { win.close(); StartApps.exec(app, a.command) } })
        if (items.length > 0) items.push({ separator: true })
        if (size) {
            items.push({ label: "Unpin from Start", icon: "keep_off", run: () => StartApps.unpin(app.id) })
            items.push({ separator: true })
            for (const s of ["small", "medium", "wide", "large"])
                items.push({ label: s[0].toUpperCase() + s.slice(1), icon: s === size ? "check" : "", run: () => StartApps.resize(app.id, s) })
        } else items.push({ label: "Pin to Start", icon: "keep", run: () => StartApps.pin(app.id) })
        const p = item.mapToItem(flyout, mx, my)
        flyout.show(items, p.x, p.y)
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
                win.zone = "list"
                win.listIndex = -1
                win.tileId = ""
                win.railOpen = false
                win.lettersOpen = false
                flyout.close()
                appList.positionViewAtBeginning()
                tiles.contentY = 0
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
        else if (railOpen) railOpen = false
        else if (input.text !== "") input.clear()
        else close()
    }
    function handleKey(e) {
        const dx = e.key === Qt.Key_Right ? 1 : e.key === Qt.Key_Left ? -1 : 0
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
            if (zone === "tiles") launch(StartApps.byId[tileId])
            else if (listIndex >= 0) launch(StartApps.rows[listIndex].app)
        } else if (tab || (zone === "list" && dx > 0)) {
            if (zone === "list" && tiles.firstTile()) { zone = "tiles"; tileId = tiles.firstTile() }
            else zone = "list"
        } else if (zone === "tiles" && (dx || dy)) {
            const n = tiles.neighbour(tileId, dx, dy)
            if (n) tileId = n
            else if (dx < 0) zone = "list"
        } else if (dy) {
            lettersOpen = false
            listIndex = nextAppRow(listIndex, dy)
            appList.positionViewAtIndex(listIndex, ListView.Contain)
        } else if (!dx) return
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
            readonly property int railWidth: 48
            readonly property int listWidth: 270
            x: stage.fromTop ? 6 : 0
            width: Math.min(railWidth + listWidth + 12 + tiles.groupWidth * 2 + tiles.groupGap + 12, stage.width - 2 * x)
            height: Math.min(660, stage.height - 20)
            y: (stage.fromTop ? 0 : stage.height - height) + (stage.fromTop ? -1 : 1) * (1 - win.progress) * 80
            opacity: Math.min(1, win.progress * 1.5)
            color: MenuTheme.bgAlpha

            MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }   // clicks inside don't close it

            // ════════════ app list ════════════
            Item {
                id: listPane
                x: panel.railWidth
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
                            selected: win.zone === "list" && win.listIndex === row.index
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

            // ════════════ tiles ════════════
            StartTiles {
                id: tiles
                anchors { left: listPane.right; leftMargin: 12; right: parent.right; rightMargin: 12; top: parent.top; bottom: parent.bottom }
                anchors.topMargin: 8
                anchors.bottomMargin: 12
                visible: !win.searching
                selectedId: win.zone === "tiles" ? win.tileId : ""
                onLaunched: app => win.launch(app)
                onMenuRequested: (app, item, mx, my) => win.appMenu(app, item, mx, my)
                transform: Translate { y: (stage.fromTop ? -1 : 1) * (1 - win.progress) * 60 }
            }

            // ════════════ search results ════════════
            Item {
                id: searchPane
                anchors { left: parent.left; leftMargin: panel.railWidth; right: parent.right; top: listPane.top; bottom: listPane.bottom }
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
                    width: 360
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

                // details of the selected result
                Rectangle {
                    visible: !!win.result
                    anchors { left: resultList.right; leftMargin: 12; right: parent.right; rightMargin: 12; top: parent.top; topMargin: 12; bottom: parent.bottom; bottomMargin: 12 }
                    color: Qt.alpha(MenuTheme.surface, 0.5)

                    Column {
                        anchors { left: parent.left; right: parent.right; top: parent.top; topMargin: 32 }
                        spacing: 6
                        IconImage {
                            anchors.horizontalCenter: parent.horizontalCenter
                            implicitSize: 72
                            source: win.result ? StartApps.iconSource(win.result.icon) : ""
                        }
                        StyledText {
                            width: parent.width
                            topPadding: 8
                            leftPadding: 16; rightPadding: 16
                            horizontalAlignment: Text.AlignHCenter
                            text: win.result ? win.result.name : ""
                            textFormat: Text.PlainText
                            font.pixelSize: 18
                            elide: Text.ElideRight
                            color: MenuTheme.text
                        }
                        StyledText {
                            width: parent.width
                            leftPadding: 16; rightPadding: 16
                            horizontalAlignment: Text.AlignHCenter
                            text: win.result ? win.result.comment || win.result.genericName || "App" : ""
                            textFormat: Text.PlainText
                            font.pixelSize: 12
                            wrapMode: Text.WordWrap
                            maximumLineCount: 2
                            elide: Text.ElideRight
                            color: MenuTheme.subtext
                        }
                        Item { width: 1; height: 10 }
                        Rectangle { width: parent.width; height: 1; color: MenuTheme.surface2 }
                        Item { width: 1; height: 2 }

                        Repeater {
                            model: {
                                const app = win.result
                                if (!app) return []
                                const pinned = StartApps.sizeOf(app.id) !== ""
                                return [{ label: "Open", icon: "open_in_new", run: () => win.launch(app) },
                                        pinned ? { label: "Unpin from Start", icon: "keep_off", run: () => StartApps.unpin(app.id) }
                                               : { label: "Pin to Start", icon: "keep", run: () => StartApps.pin(app.id) }]
                                    .concat(Array.from(app.actions).slice(0, 6).map(a => ({
                                        label: a.name, icon: "chevron_right", run: () => { win.close(); StartApps.exec(app, a.command) } })))
                            }
                            delegate: Rectangle {
                                id: action
                                required property var modelData
                                width: parent.width
                                height: 34
                                color: actionArea.containsMouse ? MenuTheme.surface2 : "transparent"
                                Icon {
                                    x: 20
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: action.modelData.icon
                                    size: 17
                                    color: MenuTheme.text
                                }
                                StyledText {
                                    anchors { left: parent.left; leftMargin: 50; right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
                                    text: action.modelData.label
                                    textFormat: Text.PlainText
                                    elide: Text.ElideRight
                                    color: MenuTheme.text
                                }
                                MouseArea {
                                    id: actionArea
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    onClicked: action.modelData.run()
                                }
                            }
                        }
                    }
                }
            }

            // ════════════ search box, on the bar's side ════════════
            Rectangle {
                id: searchBox
                x: panel.railWidth
                y: stage.fromTop ? 0 : parent.height - height
                width: win.searching ? parent.width - x : panel.listWidth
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

            // ════════════ rail ════════════
            MouseArea {   // a click beside the open rail folds it
                anchors.fill: parent
                enabled: win.railOpen
                visible: enabled
                onPressed: win.railOpen = false
            }
            RectangularShadow {
                anchors.fill: rail
                visible: rail.width > panel.railWidth
                blur: 20
                color: "#66000000"
            }
            Rectangle {
                id: rail
                width: win.railOpen ? 230 : panel.railWidth
                height: parent.height
                clip: true
                color: width > panel.railWidth ? MenuTheme.bg : "transparent"
                Behavior on width { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

                component RailButton: Rectangle {
                    id: rb
                    property string icon
                    property string label
                    property bool bold: false
                    signal clicked()
                    width: rail.width
                    height: 48
                    color: rbArea.pressed ? MenuTheme.surface2 : rbArea.containsMouse ? MenuTheme.surface : "transparent"
                    Icon {
                        width: panel.railWidth
                        anchors.verticalCenter: parent.verticalCenter
                        text: rb.icon
                        size: 20
                        color: MenuTheme.text
                    }
                    StyledText {
                        x: panel.railWidth + 4
                        anchors.verticalCenter: parent.verticalCenter
                        text: rb.label
                        font.bold: rb.bold
                        color: MenuTheme.text
                    }
                    MouseArea { id: rbArea; anchors.fill: parent; hoverEnabled: true; onClicked: rb.clicked() }
                }

                RailButton { icon: "menu"; label: "START"; bold: true; onClicked: win.railOpen = !win.railOpen }

                Column {
                    anchors.bottom: parent.bottom
                    RailButton {
                        id: userButton
                        icon: "person"
                        label: Quickshell.env("USER") || "User"
                        onClicked: {
                            const p = userButton.mapToItem(flyout, 0, 0)
                            flyout.show([{ label: "Lock", icon: "lock", run: () => win.run(Compositor.lockCommand) },
                                         { label: "Sign out", icon: "logout", run: () => win.run(Compositor.logoutCommand) }], p.x + 4, p.y - 78)
                        }
                    }
                    RailButton { icon: "description"; label: "Documents"; onClicked: win.run(["sh", "-c", 'xdg-open "$(xdg-user-dir DOCUMENTS)"']) }
                    RailButton { icon: "image"; label: "Pictures"; onClicked: win.run(["sh", "-c", 'xdg-open "$(xdg-user-dir PICTURES)"']) }
                    RailButton { icon: "settings"; label: "Settings"; onClicked: { win.close(); ShellState.openSettings() } }
                    RailButton {
                        id: powerButton
                        icon: "power_settings_new"
                        label: "Power"
                        onClicked: {
                            const p = powerButton.mapToItem(flyout, 0, 0)
                            flyout.show([{ label: "Sleep", icon: "bedtime", run: () => win.run(["systemctl", "suspend"]) },
                                         { label: "Shut down", icon: "power_settings_new", run: () => win.run(["systemctl", "poweroff"]) },
                                         { label: "Restart", icon: "restart_alt", run: () => win.run(["systemctl", "reboot"]) }], p.x + 4, p.y - 110)
                        }
                    }
                }
            }
        }
    }

    StartFlyout { id: flyout; anchors.fill: parent }
}
