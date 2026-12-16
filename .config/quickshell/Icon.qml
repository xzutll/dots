import QtQuick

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
