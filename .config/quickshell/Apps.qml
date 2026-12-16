pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Data behind the launcher (Launcher.qml): installed apps, search, launching and launch counts.
// The counts are saved to ~/.local/state/quickshell/launcher.json.
Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME")
    readonly property string terminal: "kitty"      // for apps with Terminal=true (btop, nvim...)

    readonly property var apps: Array.from(DesktopEntries.applications.values)
        .filter(a => a.name && !a.noDisplay)
        .sort((a, b) => a.name.toLowerCase().localeCompare(b.name.toLowerCase()))

    property var usage: ({})                        // { id: launch count }
    property var launched: []                       // not counted yet: the list must not reorder while it closes

    // "" when the app has no icon or the icon theme lacks it: its place stays empty
    function iconSource(icon) {
        if (!icon) return ""
        return icon.startsWith("/") ? "file://" + icon : Quickshell.iconPath(icon, true)
    }

    // ───────── launching ─────────
    function launch(app) {
        launched = launched.concat([app.id])
        save.restart()
        exec(app, app.command)
    }
    function exec(app, command) {
        const cmd = Array.from(command)
        Quickshell.execDetached({
            command: app.runInTerminal ? [terminal, "-e"].concat(cmd) : cmd,
            workingDirectory: app.workingDirectory || home,
            environment: { MALLOC_CONF: null }     // set for Quickshell only (autostart line)
        })
    }

    // ───────── search: every word has to match the name, description, keywords or command ─────────
    function search(query) {
        const q = query.trim().toLowerCase()
        if (!q) return apps.slice().sort((a, b) => (usage[b.id] || 0) - (usage[a.id] || 0))   // most used first, then A-Z
        const found = match(q)
        if (found.length > 0 || !/[ㄱ-ㅣ가-힣]/.test(q)) return found
        // typed while the Korean layout was on: "략ㄷ랱" -> "firefox"
        for (const keys of hangulToKeys(q)) {
            const hits = match(keys.toLowerCase())
            if (hits.length > 0) return hits
        }
        return []
    }
    function match(q) {
        const words = q.split(/\s+/)
        const hits = []
        for (const a of apps) {
            const name = a.name.toLowerCase()
            const more = [a.genericName, Array.from(a.keywords).join(" "), Array.from(a.categories).join(" ")].join(" ").toLowerCase()
            const exe = (a.command[0] || "").split("/").pop().toLowerCase()
            let score = name === q ? 100 : 0
            for (const w of words) {
                const s = name.startsWith(w) ? 100 : startsWord(name, w) ? 80 : name.includes(w) ? 60
                    : exe.startsWith(w) ? 45 : startsWord(more, w) ? 40
                    : more.includes(w) || a.id.toLowerCase().includes(w) ? 20 : 0
                if (s === 0) { score = -1; break }
                score += s
            }
            if (score >= 0) hits.push({ app: a, score: score + Math.min(usage[a.id] || 0, 15) })
        }
        return hits.sort((x, y) => y.score - x.score).map(h => h.app)
    }
    function startsWord(text, w) {
        return text.split(/[\s\-_.()+;,\/]+/).some(t => t.startsWith(w))
    }
    // The possible keystrokes, likeliest first. fcitx turns vowel + consonant around while composing
    // ("bto" arrives as "슈ㅐ"), so each syllable may also have been typed vowel first.
    function hangulToKeys(s) {
        const cho = "r R s e E f a q Q t T d w W c z x v g".split(" ")
        const jung = "k o i O j p u P h hk ho hl y n nj np nl b m ml l".split(" ")
        const jong = " r R rt s sw sg e f fr fa fq ft fx fv fg a q qt t T d w c z x v g".split(" ")
        const jamo = "r R rt s sw sg e E f fr fa fq ft fx fv fg a q Q qt t T d w W c z x v g".split(" ").concat(jung)
        let out = [""]
        for (const ch of s) {
            const c = ch.charCodeAt(0)
            if (c >= 0xac00 && c <= 0xd7a3) {
                const i = c - 0xac00
                const a = cho[Math.floor(i / 588)], b = jung[Math.floor(i % 588 / 28)], z = jong[i % 28]
                const turned = out.length < 32 ? out.map(o => o + b + a + z) : []
                out = out.map(o => o + a + b + z).concat(turned)
            } else {
                const k = c >= 0x3131 && c <= 0x3163 ? jamo[c - 0x3131] : ch
                out = out.map(o => o + k)
            }
        }
        return out
    }

    // ───────── saving ─────────
    property bool loaded: false

    Timer {
        id: save
        interval: 700
        onTriggered: {
            if (!root.loaded) return
            const u = Object.assign({}, root.usage)
            for (const id of root.launched) u[id] = (u[id] || 0) + 1
            root.launched = []
            root.usage = u
            stateFile.setText(JSON.stringify({ usage: root.usage }, null, 2) + "\n")
        }
    }
    FileView {
        id: stateFile
        path: Config.stateDir + "/launcher.json"
        printErrors: false
        onLoaded: {
            if (root.loaded) return
            try {
                const s = JSON.parse(text())
                if (s.usage) root.usage = s.usage
            } catch (err) { console.warn("launcher.json:", err) }
            root.loaded = true
        }
        onLoadFailed: rofiHistory.path = root.home + "/.cache/rofi3.druncache"
    }
    // first start only: take over rofi's launch counts ("96 firefox.desktop")
    FileView {
        id: rofiHistory
        printErrors: false
        onLoaded: {
            const u = {}
            for (const line of text().split("\n")) {
                const m = line.match(/^(\d+) (.+)\.desktop$/)
                if (m) u[m[2]] = Number(m[1])
            }
            root.usage = u
            root.loaded = true
            save.restart()
        }
        onLoadFailed: root.loaded = true
    }
}
