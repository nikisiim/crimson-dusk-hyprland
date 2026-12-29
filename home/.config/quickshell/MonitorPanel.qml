// System monitor, opened by the Arch logo: CPU, memory, disk, temperature, uptime.
import QtQuick
import Quickshell.Io

SidePanel {
    id: win

    title: "System"
    top: true
    implicitHeight: 262 + r

    property real cpu: 0
    property real memUsed: 0
    property real memTotal: 1
    property real diskUsed: 0
    property real diskTotal: 1
    property real temp: 0
    property int uptime: 0

    IpcHandler {
        target: "monitor"
        function toggle(): void { win.open = !win.open }
    }

    // Reads only while the panel is open.
    Timer { interval: 2000; running: win.open; repeat: true; triggeredOnStart: true; onTriggered: read.running = true }
    Process {
        id: read
        // CPU use is the difference between two readings, half a second apart: busy and total time.
        command: ["sh", "-c", "cpu() { awk '/^cpu /{print $2+$3+$4+$7+$8+$9, $2+$3+$4+$5+$6+$7+$8+$9}' /proc/stat; }; cpu; sleep 0.5; cpu; " +
            "awk '/^MemTotal/{t=$2} /^MemAvailable/{a=$2} END{print (t-a)*1024, t*1024}' /proc/meminfo; " +
            "df -B1 --output=used,size / | tail -1; " +
            "for d in /sys/class/hwmon/*; do grep -qx k10temp $d/name && cat $d/temp1_input; done; " +
            "cut -d. -f1 /proc/uptime"]
        stdout: StdioCollector {
            onStreamFinished: {
                const v = text.trim().split(/\s+/).map(Number)
                win.cpu = (v[2] - v[0]) / Math.max(1, v[3] - v[1])
                win.memUsed = v[4]; win.memTotal = v[5]
                win.diskUsed = v[6]; win.diskTotal = v[7]
                win.temp = v[8] / 1000
                win.uptime = v[9]
            }
        }
    }

    function gb(n) { return (n / 1073741824).toFixed(1) }

    Column {
        width: parent.width
        spacing: 14

        Repeater {
            model: [
                { name: "CPU", level: win.cpu, text: Math.round(win.cpu * 100) + "%" },
                { name: "Memory", level: win.memUsed / win.memTotal, text: win.gb(win.memUsed) + " / " + win.gb(win.memTotal) + " GB" },
                { name: "Disk", level: win.diskUsed / win.diskTotal, text: Math.round(win.diskUsed / 1073741824) + " / " + Math.round(win.diskTotal / 1073741824) + " GB" },
                { name: "Temperature", level: win.temp / 100, text: Math.round(win.temp) + " °C" }
            ]
            Column {
                required property var modelData
                width: parent.width
                spacing: 6
                Item {
                    width: parent.width
                    height: 16
                    Text { text: modelData.name; color: win.fg; font { pixelSize: 12; bold: true } }
                    Text { anchors.right: parent.right; text: modelData.text; color: win.fg; opacity: 0.75; font.pixelSize: 12 }
                }
                // Red from 85% up.
                Rectangle {
                    width: parent.width; height: 6; radius: 3; color: win.surface
                    Rectangle {
                        width: parent.width * Math.max(0, Math.min(1, modelData.level)); height: 6; radius: 3
                        color: modelData.level >= 0.85 ? win.accent : win.fg
                    }
                }
            }
        }
        Text {
            text: "Up " + Math.floor(win.uptime / 3600) + " h " + Math.floor(win.uptime % 3600 / 60) + " min"
            color: win.fg
            opacity: 0.75
            font.pixelSize: 12
        }
    }
}
