import QtQuick
import QtQuick.Shapes

// 원형 게이지 (CPU / RAM / GPU / 온도)
Item {
    id: root
    property real value: 0
    property string valueText: Math.round(value * 100) + "%"
    property string icon
    property string label
    property color color: Theme.accent
    property real thickness: 8

    implicitWidth: 86
    implicitHeight: 86 + 20

    property real shown: value
    Behavior on shown { NumberAnimation { duration: 700; easing.type: Easing.OutCubic } }

    Item {
        id: dial
        width: 86
        height: 86

        Shape {
            anchors.fill: parent
            layer.enabled: true
            layer.samples: 8

            ShapePath {
                strokeColor: Theme.bg
                strokeWidth: root.thickness
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                PathAngleArc {
                    centerX: dial.width / 2; centerY: dial.height / 2
                    radiusX: dial.width / 2 - root.thickness / 2; radiusY: radiusX
                    startAngle: -90; sweepAngle: 360
                }
            }
            ShapePath {
                strokeColor: root.color
                strokeWidth: root.thickness
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                PathAngleArc {
                    centerX: dial.width / 2; centerY: dial.height / 2
                    radiusX: dial.width / 2 - root.thickness / 2; radiusY: radiusX
                    startAngle: -90; sweepAngle: 360 * Math.max(0.001, Math.min(1, root.shown))
                }
            }
        }

        Column {
            anchors.centerIn: parent
            spacing: -2
            Icon { anchors.horizontalCenter: parent.horizontalCenter; text: root.icon; size: 18; color: root.color; fill: 1 }
            StyledText { anchors.horizontalCenter: parent.horizontalCenter; text: root.valueText; font.bold: true; font.pixelSize: 14 }
        }
    }

    StyledText {
        anchors { top: dial.bottom; topMargin: 4; horizontalCenter: dial.horizontalCenter }
        text: root.label
        font.pixelSize: 11
        color: Theme.subtext
    }
}
