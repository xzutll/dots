pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Mpris

// waybar의 mpris 모듈 대체
Singleton {
    id: root
    readonly property var active: {
        const ps = Mpris.players.values
        for (let i = 0; i < ps.length; i++) if (ps[i].isPlaying) return ps[i]
        return ps.length > 0 ? ps[0] : null
    }

    function fmt(s) {
        s = Math.max(0, Math.floor(s || 0))
        return Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0")
    }

    // position은 자동 갱신이 안 돼서 1초마다 신호를 쏴줌
    Timer {
        running: root.active !== null && root.active.isPlaying
        interval: 1000
        repeat: true
        onTriggered: root.active.positionChanged()
    }
}
