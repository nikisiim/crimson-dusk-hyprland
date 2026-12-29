// Bluetooth panel: switch the adapter, connect, disconnect and pair devices.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Bluetooth

SidePanel {
    id: win

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool on: adapter?.enabled ?? false
    // Connected first, then paired, then new ones that have a real name.
    readonly property var devices: Bluetooth.devices.values
        .filter(d => d.paired || d.deviceName !== "")
        .sort((a, b) => (b.connected - a.connected) || (b.paired - a.paired) || a.name.localeCompare(b.name))

    title: "Bluetooth"
    action: on ? "Turn off" : "Turn on"
    onActionClicked: if (adapter) adapter.enabled = !adapter.enabled

    // Search for new devices only while the panel is open.
    Binding {
        when: win.adapter !== null && win.on
        target: win.adapter
        property: "discovering"
        value: win.open
    }

    // A new device connects by itself once pairing succeeds.
    property var wanted: null
    Connections {
        target: win.wanted
        function onPairedChanged() {
            if (win.wanted?.paired) { win.wanted.trusted = true; win.wanted.connect(); win.wanted = null }
        }
    }

    // Pairing that ended without success is forgotten, or the device would be trusted if it is paired another way later.
    // The short wait is for a success that is reported just after pairing ends.
    Timer { interval: 3000; running: win.wanted !== null && !win.wanted.pairing; onTriggered: win.wanted = null }

    IpcHandler {
        target: "bluetooth"
        function toggle(): void { win.open = !win.open }
    }

    Text {
        anchors.centerIn: parent
        visible: !win.on || win.devices.length === 0
        text: win.on ? "Searching…" : "Bluetooth is off"
        color: win.fg
        opacity: 0.6
        font.pixelSize: 12
    }

    ListView {
        id: list
        anchors { fill: parent; bottomMargin: 26 }
        visible: win.on
        clip: true
        spacing: 4
        model: ScriptModel { values: win.devices }    // changes only what differs, so your place stays
        delegate: Rectangle {
            id: row
            required property var modelData
            width: list.width
            height: 40
            radius: 8
            color: modelData.connected ? win.accent : area.containsMouse ? win.surface : "transparent"

            MouseArea {
                id: area
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    const d = row.modelData
                    if (d.connected) d.disconnect()
                    else if (d.paired) d.connect()
                    else { win.wanted = d; d.pair() }
                }
            }
            Text {
                x: 8
                anchors.verticalCenter: parent.verticalCenter
                text: String.fromCodePoint(row.modelData.connected ? 0xF00B1 : 0xF00AF)
                color: win.fg
                font { family: "Symbols Nerd Font Mono"; pixelSize: 16 }
            }
            Column {
                x: 34
                width: row.width - 42
                anchors.verticalCenter: parent.verticalCenter
                Text {
                    width: parent.width
                    text: row.modelData.name.replace(/\s+/g, " ")
                    textFormat: Text.PlainText
                    maximumLineCount: 1    // a name with line breaks must not cover other text
                    elide: Text.ElideRight
                    color: win.fg
                    font { pixelSize: 12; bold: true }
                }
                Text {
                    text: row.modelData.pairing ? "Pairing…"
                        : row.modelData.connected ? "Connected" + (row.modelData.batteryAvailable ? ", battery " + Math.round(row.modelData.battery * 100) + "%" : "")
                        : row.modelData.paired ? "Paired" : "New"
                    color: win.fg
                    opacity: 0.75
                    font.pixelSize: 10
                }
            }
        }
    }

    Text {
        anchors.bottom: parent.bottom
        text: "More settings…"
        color: more.containsMouse ? win.accent : win.fg
        font { pixelSize: 12; bold: true }
        MouseArea {
            id: more
            anchors.fill: parent
            anchors.margins: -4
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: { win.open = false; Quickshell.execDetached(["blueman-manager"]) }
        }
    }
}
