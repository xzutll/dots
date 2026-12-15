import QtQuick

// Small popup menu inside the Start menu window (right-click menus, power, account).
// items: [{ label, icon, run }] or { separator: true }
Item {
    id: root
    property var items: []
    property real px: 0
    property real py: 0
    readonly property bool open: items.length > 0

    function show(list, x, y) { px = x; py = y; items = list }
    function close() { items = [] }

    visible: open

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: root.close()
        onWheel: root.close()
    }

    Rectangle {
        id: box
        width: 220
        height: col.implicitHeight + 10
        x: Math.max(4, Math.min(root.px, root.width - width - 4))
        y: root.py + height > root.height - 4 ? Math.max(4, root.py - height) : root.py   // opens upwards near the bottom
        color: MenuTheme.surface
        border.width: 1
        border.color: MenuTheme.surface2

        MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }

        Column {
            id: col
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 1; topMargin: 5 }
            Repeater {
                model: root.items
                delegate: Rectangle {
                    id: entry
                    required property var modelData
                    readonly property bool line: !!modelData.separator
                    width: col.width
                    height: line ? 9 : 32
                    color: !line && area.containsMouse ? MenuTheme.surface2 : "transparent"

                    Rectangle {
                        visible: entry.line
                        anchors.centerIn: parent
                        width: parent.width - 20
                        height: 1
                        color: MenuTheme.overlay
                    }
                    Icon {
                        visible: !entry.line
                        x: 12
                        anchors.verticalCenter: parent.verticalCenter
                        text: entry.modelData.icon || ""
                        size: 17
                        color: MenuTheme.text
                    }
                    StyledText {
                        visible: !entry.line
                        anchors { left: parent.left; leftMargin: 40; right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                        text: entry.modelData.label || ""
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        color: MenuTheme.text
                    }
                    MouseArea {
                        id: area
                        anchors.fill: parent
                        enabled: !entry.line
                        hoverEnabled: true
                        onClicked: {
                            const run = entry.modelData.run   // closing destroys this entry
                            root.close()
                            run()
                        }
                    }
                }
            }
        }
    }
}
