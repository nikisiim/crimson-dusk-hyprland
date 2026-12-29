// Wi-Fi panel: switch the radio, pick a network, type a password for a new one.
import QtQuick
import Quickshell
import Quickshell.Io

SidePanel {
    id: win

    property bool radio: true
    property var networks: []
    property var saved: []
    property string asking: ""    // network waiting for a password, or for a yes when it has none
    property string status: ""

    title: "Wi-Fi"
    action: radio ? "Turn off" : "Turn on"
    onActionClicked: { asking = ""; toggleRadio.command = ["nmcli", "radio", "wifi", radio ? "off" : "on"]; toggleRadio.running = true }
    onOpenChanged: if (open) { asking = ""; status = ""; scan.running = true }

    IpcHandler {
        target: "wifi"
        function toggle(): void { win.open = !win.open }
    }

    function connect(net) {
        if (net.active || join.running) return
        const known = saved.includes(net.name)
        if (known) start(net, "up", "")
        else if (net.secure && !net.personal) status = "Use More settings for " + net.name    // needs more than a password
        else asking = net.name
    }
    // The password goes through standard input, so it never shows up in the process list.
    function start(net, mode, password) {
        asking = ""
        status = "Connecting to " + net.name + "…"
        join.target = net.name
        join.retry = mode === "up" && net.personal
        join.password = password
        join.command = [Quickshell.shellPath("wifi-join.sh"), mode, net.name, net.key]
        join.stdinEnabled = true
        join.running = true
    }

    Process {
        id: scan
        command: ["sh", "-c", "nmcli radio wifi; nmcli -t -f NAME,TYPE connection show | grep ':802-11-wireless$'; echo ---; nmcli -t -f IN-USE,SIGNAL,SECURITY,SSID device wifi list"]
        stdout: StdioCollector {
            onStreamFinished: {
                const unescape = s => s.replace(/\\(.)/g, "$1")
                const cut = text.indexOf("---\n")    // first one only: a network name may end in ---
                const head = text.slice(0, cut), rest = text.slice(cut + 4)
                const lines = head.trim().split("\n")
                win.radio = lines[0] === "enabled"
                win.saved = lines.slice(1).map(l => unescape(l.slice(0, l.lastIndexOf(":"))))
                if (win.asking !== "") return    // a new list would empty the password box
                const found = {}
                for (const l of rest.split("\n")) {
                    const m = l.match(/^([^:]*):(\d+):([^:]*):(.+)$/)
                    if (!m) continue
                    // OWE is encrypted but has no password: anyone can run one, so it gets no padlock
                    const s = m[3], key = s.includes("802.1X") ? "other" : /WPA[12]/.test(s) ? "wpa-psk" : s.includes("WPA3") ? "sae"
                                        : s === "OWE" ? "owe" : ["", "--", "OWE-TM"].includes(s) ? "open" : "other"
                    const net = { active: m[1] === "*", signal: Number(m[2]), key: key, secure: key !== "open" && key !== "owe",
                                  personal: key === "wpa-psk" || key === "sae", name: unescape(m[4]) }
                    const old = found[net.name]
                    // a protected network is never replaced by an open one with the same name, however strong
                    if (!old || net.active || (!old.active && (net.secure > old.secure || (net.secure === old.secure && net.signal > old.signal)))) found[net.name] = net
                }
                win.networks = Object.values(found).sort((a, b) => b.active - a.active || b.signal - a.signal)
            }
        }
    }
    // Refresh while open, but not under the user's fingers while they type.
    Timer { interval: 8000; repeat: true; running: win.open && win.asking === ""; onTriggered: scan.running = true }

    Process { id: toggleRadio; onExited: scan.running = true }

    Process {
        id: join
        property string target
        property string password
        property bool retry
        onStarted: {
            if (password) write(password + "\n")
            password = ""
            stdinEnabled = false
        }
        onExited: code => {
            win.status = code === 0 ? "Connected to " + target : "Could not connect to " + target
            if (code === 10 && retry) win.asking = target    // the password was refused
            scan.running = true
        }
    }

    Text {
        id: line
        width: parent.width
        visible: text !== ""
        height: visible ? implicitHeight + 6 : 0
        text: !win.radio ? "Wi-Fi is off" : win.status
        textFormat: Text.PlainText
        elide: Text.ElideRight
        color: win.fg
        opacity: 0.75
        font.pixelSize: 11
    }

    ListView {
        id: list
        anchors { fill: parent; topMargin: line.height; bottomMargin: 26 }
        visible: win.radio
        clip: true
        spacing: 4
        model: ScriptModel { values: win.networks; objectProp: "name" }    // changes only what differs, so your place stays
        delegate: Rectangle {
            id: row
            required property var modelData
            // The model keeps old data in a row that moves, so look up the newest.
            readonly property var net: win.networks.find(n => n.name === modelData.name) ?? modelData
            readonly property bool typing: win.asking === net.name
            width: list.width
            height: typing ? 70 : 34
            radius: 8
            color: net.active ? win.accent : area.containsMouse || typing ? win.surface : "transparent"

            MouseArea {
                id: area
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: win.connect(row.net)
            }
            Text {
                x: 8; y: 8
                text: String.fromCodePoint([0xF091F, 0xF0922, 0xF0925, 0xF0928][Math.min(3, Math.floor(row.net.signal / 25))])
                color: win.fg
                font { family: "Symbols Nerd Font Mono"; pixelSize: 16 }
            }
            Text {
                x: 34; y: 9
                width: row.width - 64
                text: row.net.name
                textFormat: Text.PlainText
                maximumLineCount: 1    // a name with line breaks must not cover other rows
                elide: Text.ElideRight
                color: win.fg
                font { pixelSize: 12; bold: true }
            }
            Text {
                x: row.width - 24; y: 9
                visible: row.net.secure
                text: String.fromCodePoint(0xF033E)
                color: win.fg
                font { family: "Symbols Nerd Font Mono"; pixelSize: 13 }
            }
            // A new network without a password: join only on a second click, as the list can move under the first.
            Rectangle {
                visible: row.typing && !row.net.secure
                x: 8; y: 36
                width: row.width - 16
                height: 28
                radius: 6
                color: yes.containsMouse ? win.accent : win.bg
                Text { anchors.centerIn: parent; text: "Join without a password"; color: win.fg; font { pixelSize: 12; bold: true } }
                MouseArea {
                    id: yes
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: win.start(row.net, "new", "")
                }
            }
            // Password field: cream like the launcher's search. Enter connects.
            Rectangle {
                visible: row.typing && row.net.secure
                x: 8; y: 36
                width: row.width - 16
                height: 28
                radius: 6
                color: win.fg
                TextInput {
                    anchors { fill: parent; leftMargin: 8; rightMargin: 8 }
                    verticalAlignment: TextInput.AlignVCenter
                    echoMode: TextInput.Password
                    clip: true
                    color: win.bg
                    font.pixelSize: 12
                    onVisibleChanged: if (visible) { text = ""; forceActiveFocus() }
                    Component.onCompleted: if (row.typing && row.net.secure) forceActiveFocus()
                    onAccepted: if (text !== "") {
                        win.start(row.net, win.saved.includes(row.net.name) ? "replace" : "new", text)
                        text = ""
                    }
                }
            }
        }
    }

    // The old full settings, for anything this list does not do.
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
            onClicked: { win.open = false; Quickshell.execDetached(["ghostty", "-e", "nmtui"]) }
        }
    }
}
