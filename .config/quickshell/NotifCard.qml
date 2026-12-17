import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Notifications

// One notification. `notif` = the live Notification (popups, or a history entry still open);
// `entry` = a history entry from Notifs.history (dashboard), which outlives the notification.
Rectangle {
    id: root
    property var notif: null
    property var entry: null
    property bool popup: false
    readonly property bool hovered: hov.hovered

    // live values while the notification is open, else the saved copy
    readonly property var src: notif || entry
    readonly property string appName: src ? (src.appName || "Notification") : ""
    readonly property string summary: src ? (src.summary || "") : ""
    readonly property string body: src ? (src.body || "") : ""
    readonly property bool critical: !!src && src.urgency === NotificationUrgency.Critical
    readonly property string timeText: {
        if (!entry) return ""
        const d = new Date(entry.time), now = new Date()
        return d.toDateString() === now.toDateString()
            ? Qt.locale("en_US").toString(d, "HH:mm") : Qt.locale("en_US").toString(d, "MMM d")
    }
    // only actions with a label get a button
    readonly property var actions: notif ? Array.prototype.filter.call(notif.actions, a => a.text !== "") : []

    readonly property string iconSource: {
        if (!src) return ""
        if (src.image) return src.image
        const i = src.appIcon
        if (!i) return ""
        if (i.startsWith("/")) return "file://" + i
        if (i.includes("://")) return i
        return Quickshell.iconPath(i)
    }

    implicitHeight: layout.implicitHeight + 20
    radius: MenuTheme.radius
    // popup: bar-coloured box with a chip-coloured edge; in the dashboard: a plain chip.
    // critical notifications get the accent edge
    color: popup ? MenuTheme.bgAlpha : MenuTheme.surface
    border.width: 1
    border.color: critical ? MenuTheme.accent
        : popup ? MenuTheme.surface : "transparent"

    HoverHandler { id: hov }

    RowLayout {
        id: layout
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 10 }
        spacing: 12

        ClippingRectangle {
            Layout.preferredWidth: 36
            Layout.preferredHeight: 36
            Layout.alignment: Qt.AlignTop
            radius: MenuTheme.radius
            color: root.popup ? MenuTheme.surface : MenuTheme.bg
            Icon { anchors.centerIn: parent; text: "notifications"; fill: 1; color: MenuTheme.subtext; visible: img.status !== Image.Ready }
            Image {
                id: img
                anchors.fill: parent
                source: root.iconSource
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                sourceSize.width: 108           // a full-size screenshot would take tens of MB
                sourceSize.height: 108
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            RowLayout {
                Layout.fillWidth: true
                StyledText {
                    Layout.fillWidth: true
                    text: root.appName
                    font.pixelSize: 11
                    color: MenuTheme.subtext
                    elide: Text.ElideRight
                }
                StyledText {
                    visible: text !== ""
                    text: root.timeText
                    font.pixelSize: 11
                    color: MenuTheme.subtext
                }
                IconButton {
                    icon: "close"; size: 15
                    implicitWidth: 22; implicitHeight: 22
                    onClicked: root.entry ? Notifs.remove(root.entry) : root.notif.dismiss()
                }
            }

            StyledText {
                Layout.fillWidth: true
                text: root.summary
                font.bold: true
                font.pixelSize: 12
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
            }

            StyledText {
                Layout.fillWidth: true
                visible: text !== ""
                text: root.body
                textFormat: Text.StyledText
                wrapMode: Text.Wrap
                maximumLineCount: root.popup ? 3 : 4
                elide: Text.ElideRight
                font.pixelSize: 12
                color: MenuTheme.subtext
            }

            Flow {
                Layout.fillWidth: true
                Layout.topMargin: 4
                spacing: 6
                visible: root.actions.length > 0

                Repeater {
                    model: root.actions
                    delegate: Rectangle {
                        id: action
                        required property var modelData
                        implicitWidth: actionText.implicitWidth + 20
                        implicitHeight: 24
                        radius: MenuTheme.radius
                        color: actionArea.containsMouse ? MenuTheme.surface2 : root.popup ? MenuTheme.surface : MenuTheme.bg
                        StyledText { id: actionText; anchors.centerIn: parent; text: action.modelData.text; font.pixelSize: 12 }
                        MouseArea {
                            id: actionArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: action.modelData.invoke()
                        }
                    }
                }
            }
        }
    }
}
