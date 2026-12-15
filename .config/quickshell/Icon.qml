import QtQuick

// Material Symbols 아이콘 (text: "volume_up" 처럼 이름으로 씀)
Text {
    id: root
    property real fill: 0
    property int size: 18

    color: Theme.text
    font.family: Theme.iconFont
    font.pixelSize: size
    font.variableAxes: ({ "FILL": root.fill, "wght": 500 })
    verticalAlignment: Text.AlignVCenter
    horizontalAlignment: Text.AlignHCenter
}
