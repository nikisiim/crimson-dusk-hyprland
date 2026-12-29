// Battery panel: charge, time left, power mode and screen brightness.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower

SidePanel {
    id: win

    property int level
    property bool charging
    property bool discharging
    property int brightness: 100

    readonly property int seconds: charging ? UPower.displayDevice.timeToFull : UPower.displayDevice.timeToEmpty
    readonly property string time: {
        if (seconds <= 0) return discharging ? "Calculating time left…" : "Plugged in"
        const h = Math.floor(seconds / 3600), m = Math.floor(seconds % 3600 / 60)
        return (h ? h + " h " : "") + m + " min " + (charging ? "until full" : "left")
    }

    // Never below 5%, so the screen cannot go black.
    function setBrightness(x) {
        brightness = Math.round(Math.max(0.05, Math.min(1, x)) * 100)
        Quickshell.execDetached(["brightnessctl", "-q", "set", brightness + "%"])
    }

    title: "Battery"
    implicitHeight: content.implicitHeight + 48 + r
    onOpenChanged: if (open) read.running = true
    // also while open: unplugging dims the screen behind our back
    Timer { interval: 300; running: win.open; repeat: true; onTriggered: read.running = true }

    IpcHandler {
        target: "battery"
        function toggle(): void { win.open = !win.open }
    }

    Process {
        id: read
        command: ["brightnessctl", "-m"]
        stdout: StdioCollector { onStreamFinished: win.brightness = parseInt(text.split(",")[3]) }
    }

    Column {
        id: content
        width: parent.width
        spacing: 8

        Text {
            text: win.level + "%"
            color: win.level <= 15 && !win.charging ? win.accent : win.fg
            font { pixelSize: 36; bold: true }
        }
        Text { text: win.time; color: win.fg; opacity: 0.75; font.pixelSize: 12; bottomPadding: 6 }

        Text { text: "Power mode"; color: win.fg; font { pixelSize: 12; bold: true } }
        Row {
            width: parent.width
            spacing: 4
            Repeater {
                model: [
                    { name: "Saver", profile: PowerProfile.PowerSaver },
                    { name: "Balanced", profile: PowerProfile.Balanced },
                    { name: "Performance", profile: PowerProfile.Performance }
                ]
                Rectangle {
                    id: mode
                    required property var modelData
                    width: (content.width - 8) / 3
                    height: 32
                    radius: 8
                    color: PowerProfiles.profile === modelData.profile ? win.accent : area.containsMouse ? win.surface : "transparent"
                    border { width: 1; color: win.surface }
                    Text {
                        anchors.centerIn: parent
                        text: mode.modelData.name
                        color: win.fg
                        font { pixelSize: 11; bold: true }
                    }
                    MouseArea {
                        id: area
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: PowerProfiles.profile = mode.modelData.profile
                    }
                }
            }
        }

        Text { text: "Brightness"; color: win.fg; topPadding: 8; font { pixelSize: 12; bold: true } }
        Item {
            width: parent.width
            height: 22
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: String.fromCodePoint(0xF00E0)
                color: win.fg
                font { family: "Symbols Nerd Font Mono"; pixelSize: 16 }
            }
            Rectangle {
                id: track
                x: 28
                width: parent.width - 64
                height: 6
                radius: 3
                anchors.verticalCenter: parent.verticalCenter
                color: win.surface
                Rectangle { width: parent.width * win.brightness / 100; height: parent.height; radius: 3; color: win.accent }
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -8
                    cursorShape: Qt.PointingHandCursor
                    onPressed: e => win.setBrightness((e.x - 8) / track.width)
                    onPositionChanged: e => win.setBrightness((e.x - 8) / track.width)
                }
            }
            Text {
                anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                text: win.brightness
                color: win.fg
                opacity: 0.75
                font.pixelSize: 11
            }
        }
    }
}
