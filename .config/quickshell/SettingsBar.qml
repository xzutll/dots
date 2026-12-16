import QtQuick

// Settings > Bar: which bar, clock format and the modules it shows. Applied at once, saved by Config.qml.
Column {
    id: root
    spacing: 10

    // a row of buttons of the same width, one of them chosen
    component Choice: Row {
        id: choice
        property var options: []               // [{ value, label }]
        property var value
        signal picked(var value)
        width: parent.width
        spacing: 6

        Repeater {
            model: choice.options
            delegate: Rectangle {
                id: chip
                required property var modelData
                readonly property bool active: choice.value === modelData.value
                width: Math.floor((choice.width - choice.spacing * (choice.options.length - 1)) / choice.options.length)
                height: 34
                radius: MenuTheme.radius
                color: active ? MenuTheme.accent : chipArea.containsMouse ? MenuTheme.surface2 : MenuTheme.surface
                Behavior on color { ColorAnimation { duration: MenuTheme.animFast } }

                StyledText {
                    anchors.centerIn: parent
                    text: chip.modelData.label
                    font.pixelSize: 12
                    font.bold: true
                    color: chip.active ? MenuTheme.bg : MenuTheme.text
                }
                MouseArea {
                    id: chipArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: choice.picked(chip.modelData.value)
                }
            }
        }
    }

    component Group: Section {
        id: group
        property string title
        default property alias body: col.data
        width: parent.width
        Column {
            id: col
            width: parent.width
            spacing: 8
            StyledText { text: group.title; font.bold: true }
        }
    }

    Group {
        title: "Style"
        Choice {
            options: Config.barTypes.map(t => ({ value: t, label: t }))
            value: Config.barType
            onPicked: v => Config.barType = v
        }
    }

    Group {
        title: "Clock"
        Choice {
            options: [{ value: true, label: "24-hour" }, { value: false, label: "12-hour" }]
            value: Config.clock24
            onPicked: v => Config.clock24 = v
        }
    }

    Group {
        title: "Modules"
        Column {
            width: parent.width
            Repeater {
                model: Config.barModules[Config.barType]
                delegate: Item {
                    id: row
                    required property var modelData
                    readonly property bool on: Config.hiddenModules.indexOf(modelData.id) === -1
                    width: parent.width
                    height: 34

                    Rectangle {
                        anchors { fill: parent; leftMargin: -6; rightMargin: -6 }
                        radius: MenuTheme.radius
                        color: rowArea.containsMouse ? Qt.alpha(MenuTheme.surface, 0.5) : "transparent"
                    }
                    StyledText {
                        anchors.verticalCenter: parent.verticalCenter
                        text: row.modelData.label
                        font.pixelSize: 12
                        color: row.on ? MenuTheme.text : MenuTheme.subtext
                    }
                    Rectangle {          // switch
                        anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                        width: 34; height: 18
                        radius: MenuTheme.radius
                        color: row.on ? MenuTheme.accent : MenuTheme.surface2
                        Behavior on color { ColorAnimation { duration: MenuTheme.animFast } }
                        Rectangle {
                            x: row.on ? parent.width - width - 3 : 3
                            anchors.verticalCenter: parent.verticalCenter
                            width: 12; height: 12
                            radius: 2
                            color: row.on ? MenuTheme.bg : MenuTheme.subtext
                            Behavior on x { NumberAnimation { duration: MenuTheme.animFast; easing.type: Easing.OutCubic } }
                        }
                    }
                    MouseArea {
                        id: rowArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Config.setModule(row.modelData.id, !row.on)
                    }
                }
            }
        }
    }
}
