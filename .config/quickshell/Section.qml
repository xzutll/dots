import QtQuick

// Dashboard section — fades/rises in one after another, in `order`
Rectangle {
    id: root
    property int order: 0
    property real reveal: 1
    property real padding: 12
    default property alias content: inner.data

    readonly property real t: Math.max(0, Math.min(1, (reveal - order * 0.08) / 0.6))

    implicitHeight: inner.childrenRect.height + padding * 2
    radius: MenuTheme.radius
    color: Qt.alpha(MenuTheme.surface, 0.35)
    opacity: t
    transform: Translate { y: (1 - root.t) * 16 }

    Item {
        id: inner
        anchors.fill: parent
        anchors.margins: root.padding
    }
}
