import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Notifications

// 오른쪽 위에 슝 하고 들어오는 알림 토스트
PanelWindow {
    id: win
    anchors { top: true; right: true }
    margins { top: MenuTheme.barMargin; right: MenuTheme.barMargin + 2 }
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 0
    implicitWidth: 380
    implicitHeight: Math.max(1, col.implicitHeight)
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-notifications"
    mask: Region { item: col }

    Column {
        id: col
        width: parent.width
        spacing: 8

        Repeater {
            model: Notifs.tracked
            delegate: Item {
                id: wrap
                required property var modelData
                property bool shown: false

                width: col.width
                height: shown ? card.implicitHeight : 0
                visible: shown || height > 0
                Behavior on height { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }

                NotifCard {
                    id: card
                    notif: wrap.modelData
                    popup: true
                    width: parent.width
                    x: wrap.shown ? 0 : width + 30
                    opacity: wrap.shown ? 1 : 0
                    Behavior on x { NumberAnimation { duration: 420; easing.type: Easing.OutBack; easing.overshoot: 1.1 } }
                    Behavior on opacity { NumberAnimation { duration: 250 } }
                    onHoveredChanged: hovered ? life.stop() : (wrap.shown && life.interval > 0 ? life.restart() : null)
                }

                Timer {
                    id: life
                    interval: {
                        const n = wrap.modelData
                        if (n.urgency === NotificationUrgency.Critical) return 0
                        return n.expireTimeout > 0 ? n.expireTimeout : 6000     // already in ms
                    }
                    onTriggered: {
                        wrap.shown = false
                        if (wrap.modelData.transient) gone.start()
                    }
                }
                // transient: not in the history, so close it once it has slid out
                Timer { id: gone; interval: 450; onTriggered: wrap.modelData.expire() }

                Connections {
                    target: Notifs
                    function onPopRequested() {
                        const v = Notifs.tracked.values
                        if (v.length > 0 && v[v.length - 1] === wrap.modelData) {
                            wrap.shown = true
                            if (life.interval > 0) life.restart()
                        }
                    }
                }

                Component.onCompleted: {
                    if (!Notifs.dnd && Notifs.isFresh(modelData)) {
                        shown = true
                        if (life.interval > 0) life.start()
                    }
                }
            }
        }
    }
}
