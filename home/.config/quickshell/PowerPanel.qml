// Power panel: shut down, restart, lock, sleep.
import QtQuick
import Quickshell
import Quickshell.Io

SidePanel {
    id: win

    title: "Power"
    implicitHeight: 236 + r - 16    // only as tall as the four rows

    IpcHandler {
        target: "power"
        function toggle(): void { win.open = !win.open }
    }

    Column {
        anchors.bottom: parent.bottom
        width: parent.width
        spacing: 4
        Repeater {
            model: [
                { glyph: 0xF0425, name: "Shut down", command: ["systemctl", "poweroff"] },
                { glyph: 0xF0709, name: "Restart", command: ["systemctl", "reboot"] },
                { glyph: 0xF033E, name: "Lock", command: [Quickshell.env("HOME") + "/.config/hypr/lock.sh"] },
                { glyph: 0xF04B2, name: "Sleep", command: ["systemctl", "suspend"] }
            ]
            Rectangle {
                id: row
                required property var modelData
                width: parent.width
                height: 40
                radius: 8
                color: area.containsMouse ? win.accent : "transparent"
                Text {
                    x: 10
                    anchors.verticalCenter: parent.verticalCenter
                    text: String.fromCodePoint(row.modelData.glyph)
                    color: win.fg
                    font { family: "Symbols Nerd Font Mono"; pixelSize: 18 }
                }
                Text {
                    x: 40
                    anchors.verticalCenter: parent.verticalCenter
                    text: row.modelData.name
                    color: win.fg
                    font { pixelSize: 13; bold: true }
                }
                MouseArea {
                    id: area
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: { win.open = false; Quickshell.execDetached(row.modelData.command) }
                }
            }
        }
    }
}
