pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// 대시보드 빠른 토글들 (Wi-Fi / 블루투스 / 야간 모드 / 스크린샷)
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

    // 켜져 있는 동안만 wlsunset 실행 → 끄면 프로세스 종료되면서 색온도 복구
    // 낮/밤 온도가 사실상 같아 좌표는 의미 없지만, 없으면 일출 계산이 NaN 이 됨
    Process {
        running: root.nightLight
        command: ["wlsunset", "-T", "4001", "-t", "4000", "-l", "0", "-L", "0"]
    }
}
