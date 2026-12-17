pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications

// 알림 데몬 (mako/dunst 대체). 실행 전에 mako/dunst는 꺼야 함.
//
// tracked = notifications that are still open (used by the popups).
// history = what the dashboard lists, newest first. Like dunst's history, an entry stays
//           after the app closes its notification, and it is saved to ~/.cache so it
//           survives a Quickshell restart. Only the X button / "clear all" removes it.
Singleton {
    id: root
    property bool dnd: false
    property var arrivals: ({})
    readonly property var tracked: server.trackedNotifications
    property var history: []
    readonly property int count: history.length

    readonly property int maxHistory: 50
    readonly property string cacheDir: Quickshell.env("HOME") + "/.cache/quickshell"
    property bool historyLoaded: false

    function isFresh(n) { return !!n && (Date.now() - (arrivals[n.id] || 0)) < 2000 }

    // dunstctl history-pop 대신: 가장 최근 알림을 팝업으로 다시 보여줌 (Type-2 알림 버튼 우클릭)
    signal popRequested()
    function popLatest() { popRequested() }

    // a plain copy of a notification; `live` is the Notification while it is still open
    function snapshot(n, old) {
        return {
            key: old ? old.key : Date.now() + "-" + n.id,
            time: old ? old.time : Date.now(),
            appName: n.appName || "",
            appIcon: n.appIcon || "",
            image: n.image || "",
            summary: n.summary || "",
            body: n.body || "",
            urgency: n.urgency,
            live: n
        }
    }

    function markClosed(n) {
        const i = history.findIndex(e => e.live === n)
        if (i < 0) return
        const e = snapshot(n, history[i])
        e.live = null
        if (e.image.startsWith("image://")) e.image = ""     // in-memory image, gone with the notification
        const h = history.slice()
        h[i] = e
        history = h
        save()
    }

    function remove(entry) {
        history = history.filter(e => e.key !== entry.key)
        if (entry.live) entry.live.dismiss()
        save()
    }

    function clearAll() {
        history = []
        const v = server.trackedNotifications.values
        const all = []
        for (let i = 0; i < v.length; i++) all.push(v[i])
        for (let i = 0; i < all.length; i++) all[i].dismiss()
        save()
    }

    function save() { saveTimer.restart() }

    Timer {
        id: saveTimer
        interval: 500
        onTriggered: {
            const out = root.history.map(e => ({
                key: e.key, time: e.time, appName: e.appName, appIcon: e.appIcon,
                image: e.image.startsWith("image://") ? "" : e.image,
                summary: e.summary, body: e.body, urgency: e.urgency
            }))
            historyFile.setText(JSON.stringify(out))
        }
    }

    FileView {
        id: historyFile
        path: root.cacheDir + "/notifications.json"
        printErrors: false
        onLoaded: {
            if (root.historyLoaded) return
            root.historyLoaded = true
            try {
                const saved = JSON.parse(text()).map(e => Object.assign(e, { live: null }))
                root.history = root.history.concat(saved).slice(0, root.maxHistory)
            } catch (err) {}
        }
        onLoadFailed: root.historyLoaded = true
    }

    Component.onCompleted: Quickshell.execDetached(["mkdir", "-p", cacheDir])

    NotificationServer {
        id: server
        bodySupported: true
        bodyMarkupSupported: true
        imageSupported: true
        actionsSupported: true
        persistenceSupported: true
        onNotification: n => {
            // "don't keep me in history" and no popup either: nothing would ever close it
            if (n.transient && root.dnd) return
            const id = n.id
            root.arrivals[id] = Date.now()
            n.tracked = true
            n.closed.connect(() => { delete root.arrivals[id]; root.markClosed(n) })
            if (n.transient) return                      // NotifPopups.qml expires it after the popup
            const all = [root.snapshot(n, null)].concat(root.history)
            root.history = all.slice(0, root.maxHistory)
            // a tracked notification stays in memory until it is closed: close those that left the history
            all.slice(root.maxHistory).forEach(e => { if (e.live) e.live.expire() })
            root.save()
        }
    }
}
