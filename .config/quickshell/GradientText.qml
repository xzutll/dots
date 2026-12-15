import QtQuick

// Big bold text in the accent colour (dashboard clock). Name kept from the old gradient version.
Text {
    property int pixelSize: 56
    color: MenuTheme.accent
    font.family: MenuTheme.font
    font.pixelSize: pixelSize
    font.bold: true
}
