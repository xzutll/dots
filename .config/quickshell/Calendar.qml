import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: root
    property var today: new Date()
    property int viewYear: today.getFullYear()
    property int viewMonth: today.getMonth()
    spacing: 4

    function reset() { viewYear = today.getFullYear(); viewMonth = today.getMonth() }
    function shift(n) {
        let m = viewMonth + n, y = viewYear
        if (m < 0) { m = 11; y-- } else if (m > 11) { m = 0; y++ }
        viewMonth = m; viewYear = y
    }

    readonly property var cells: {
        const first = new Date(viewYear, viewMonth, 1).getDay()
        const days = new Date(viewYear, viewMonth + 1, 0).getDate()
        const out = []
        for (let i = 0; i < first; i++) out.push(0)
        for (let d = 1; d <= days; d++) out.push(d)
        while (out.length % 7) out.push(0)
        return out
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 0
        StyledText {
            Layout.fillWidth: true
            text: Qt.locale("en_US").standaloneMonthName(root.viewMonth, Locale.LongFormat) + " " + root.viewYear
            font.bold: true
            font.pixelSize: 13
        }
        IconButton { icon: "chevron_left"; implicitWidth: 26; implicitHeight: 26; onClicked: root.shift(-1) }
        IconButton { icon: "chevron_right"; implicitWidth: 26; implicitHeight: 26; onClicked: root.shift(1) }
    }

    Grid {
        columns: 7
        spacing: 2

        Repeater {
            model: ["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"]
            delegate: StyledText {
                required property string modelData
                required property int index
                width: 28
                height: 20
                horizontalAlignment: Text.AlignHCenter
                text: modelData
                font.pixelSize: 11
                color: MenuTheme.subtext
            }
        }

        Repeater {
            model: root.cells
            delegate: Rectangle {
                id: cell
                required property int modelData
                required property int index
                readonly property bool isToday: modelData === root.today.getDate()
                    && root.viewMonth === root.today.getMonth()
                    && root.viewYear === root.today.getFullYear()
                width: 28
                height: 24
                radius: MenuTheme.radius
                color: isToday ? MenuTheme.accent : "transparent"

                StyledText {
                    anchors.centerIn: parent
                    text: cell.modelData > 0 ? cell.modelData : ""
                    font.pixelSize: 12
                    font.bold: cell.isToday
                    color: cell.isToday ? MenuTheme.bg
                        : (cell.index % 7 === 0 || cell.index % 7 === 6) ? MenuTheme.subtext : MenuTheme.text
                }
            }
        }
    }
}
