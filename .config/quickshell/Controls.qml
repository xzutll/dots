pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property bool wifiOn: false
    property bool btOn: false
    property bool nightLight: false

    function setWifi(on) { wifiOn = on; Quickshell.execDetached(["nmcli", "radio", "wifi", on ? "on" : "off"]) }
    function setBt(on) { btOn = on; Quickshell.execDetached(["bluetoothctl", "power", on ? "on" : "off"]) }

    function screenshot() {
        ShellState.dashboardOpen = false
        Quickshell.execDetached(["sh", "-c", "sleep 0.4; grim -g \"$(slurp)\" - | wl-copy && notify-send -a Screenshot 'Screenshot' 'Copied to clipboard'"])
    }

    Process {
        id: poll
        command: ["sh", "-c", "nmcli radio wifi 2>/dev/null; bluetoothctl show 2>/dev/null | grep -q 'Powered: yes' && echo bt-on || echo bt-off"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.wifiOn = text.startsWith("enabled")
                root.btOn = text.indexOf("bt-on") !== -1
            }
        }
    }

    Timer {
        interval: 4000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: poll.running = true
    }

    // wlsunset runs only while this is on; stopping it restores the colours.
    // The location doesn't matter, but without one the sunrise calculation gives NaN.
    Process {
        running: root.nightLight
        command: ["wlsunset", "-T", "4001", "-t", "4000", "-l", "0", "-L", "0"]
    }
}
