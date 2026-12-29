//@ pragma UseQApplication
//@ pragma Env QT_SCALE_FACTOR=1.2
// Left side bar and top workspaces. Colors: the crimson-dusk palette.
// The screen is at scale 1.25 for apps; 1.2 keeps the desktop itself at the size of 1.5.
import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Bluetooth
import Quickshell.Services.Pipewire
import Quickshell.Services.SystemTray

ShellRoot {
    id: root

    Launcher {}
    Notifications { id: notes }
    History { id: history; store: notes; bar: sideBar }
    Wifi { id: wifiPanel; bar: sideBar }
    BluetoothPanel { id: btPanel; bar: sideBar }
    VolumePanel { id: volumePanel; bar: sideBar }
    PowerPanel { id: powerPanel; bar: sideBar }
    MusicPanel { id: musicPanel; bar: sideBar }
    Keyboard {}
    ClockPanel { id: clockPanel; bar: sideBar; now: clock }
    MonitorPanel { id: monitorPanel; bar: sideBar }
    BatteryPanel { id: batteryPanel; bar: sideBar; level: root.battery; charging: root.charging; discharging: root.discharging }

    // Super+F: hide both bars so windows use the whole screen.
    property bool bare: false
    // 0 shown, 1 hidden. Only what is drawn slides; the bar windows stay where they are.
    property real slide: bare ? 1 : 0
    Behavior on slide { NumberAnimation { duration: 300; easing.type: Easing.InOutCubic } }
    IpcHandler { target: "bars"; function toggle(): void { root.show(null); root.bare = !root.bare } }

    // Only one corner panel is open at a time.
    function show(panel) {
        for (const p of [history, wifiPanel, btPanel, volumePanel, powerPanel, clockPanel, batteryPanel, monitorPanel, musicPanel])
            p.open = p === panel && !p.open
    }

    readonly property color bg: Theme.bg
    readonly property color surface: Theme.surface
    readonly property color fg: Theme.fg
    readonly property color muted: Theme.muted
    readonly property color accent: Theme.accent

    property int battery: 0
    property bool charging: false
    property bool discharging: false
    // Battery saver like Windows: a first step at 25%, more at 10%, off again once plugged in.
    // Empty until the level is known, so a restart never runs "off" and "on" at once.
    readonly property string saver: !battery ? "" : !discharging ? "off" : battery <= 10 ? "on" : battery <= 25 ? "low" : ""
    onSaverChanged: if (saver) run([Quickshell.shellPath("battery-saver.sh"), saver])
    readonly property bool almostEmpty: discharging && battery > 0 && battery <= 5
    onAlmostEmptyChanged: if (almostEmpty) run(["notify-send", "-u", "critical", "-a", "Low battery", "Battery almost empty: " + battery + "%", "Plug in the charger now, or your laptop will turn off."])
    property bool wifi: false

    readonly property var sink: Pipewire.defaultAudioSink
    PwObjectTracker { objects: [root.sink] }

    function icon(code) { return String.fromCodePoint(code) }
    function run(cmd) { Quickshell.execDetached(cmd) }

    // Every second, not every minute: after sleep a minute timer shows the old time for up to a minute.
    SystemClock { id: clock; precision: SystemClock.Seconds }

    // Proton VPN stays in the background only while connected: closing its window
    // while disconnected quits it.
    property bool vpn: false
    property var vpnWindows: []
    Connections {
        target: Hyprland
        function onRawEvent(event) {
            const d = event.data.split(",")
            if (event.name === "openwindow" && d[2] === "proton.vpn.app.gtk") root.vpnWindows.push(d[0])
            else if (event.name === "closewindow" && root.vpnWindows.includes(d[0])) vpnQuit.restart()
        }
    }
    Timer {
        id: vpnQuit
        interval: 1000
        onTriggered: root.run(["sh", "-c", "hyprctl clients -j | grep -q '\"class\": \"proton.vpn.app.gtk\"' || nmcli -t -f TYPE,NAME connection show --active | grep -qE '^(wireguard|vpn):ProtonVPN ' || pkill -f '^/usr/bin/python /usr/bin/protonvpn-app'"])
    }
    // Tray click on the VPN: hide its window if it is on this workspace, otherwise show it here.
    // Its icon ignores plain clicks, so ask the running app to show itself (0.2 s; a second start takes 1.4 s).
    function showVpn() {
        root.run(["sh", "-c", "busctl --user call proton.vpn.app.gtk /proton/vpn/app/gtk org.freedesktop.Application Activate 'a{sv}' 0 || protonvpn-app"])
    }
    function toggleVpn() {
        const show = () => root.showVpn()
        const t = Hyprland.toplevels.values.find(t => t.wayland?.appId === "proton.vpn.app.gtk")
        if (!t) return show()
        const elsewhere = t.workspace?.id !== Hyprland.focusedWorkspace?.id
        t.wayland.close()    // the app only hides while it has a tray icon
        if (elsewhere) vpnShow.restart()
    }
    Timer { id: vpnShow; interval: 100; onTriggered: root.showVpn() }

    // Update at once when a network connection changes.
    // setpriv: it must end with the bar, or every restart leaves one running.
    Process { command: ["setpriv", "--pdeathsig", "TERM", "nmcli", "monitor"]; running: true; stdout: SplitParser { onRead: { status.running = true; settle.restart() } } }
    // A check that was already running ignores the line above, so look once more when the changes stop.
    Timer { id: settle; interval: 500; onTriggered: status.running = true }

    // Battery and Wi-Fi, read every 15 seconds (network and charger changes are read at once).
    Process {
        id: status
        command: ["sh", "-c", "cat /sys/class/power_supply/BAT*/capacity 2>/dev/null | head -1 | grep . || echo 0; grep -qsx 0 /sys/class/power_supply/A*/online && echo Discharging || cat /sys/class/power_supply/BAT*/status 2>/dev/null | head -1 | sed 's/^Discharging$/Charging/' | grep . || echo Full; nmcli -t -f TYPE,STATE device | grep -c '^wifi:connected$'; nmcli -t -f TYPE,NAME connection show --active | grep -cE '^(wireguard|vpn):ProtonVPN '"]
        stdout: StdioCollector {
            onStreamFinished: {
                const l = text.trim().split("\n")
                root.charging = l[1] !== "Discharging"    // plugged in, also when already full
                root.discharging = l[1] === "Discharging"
                root.battery = parseInt(l[0])
                root.wifi = l[2] !== "0"
                root.vpn = l[3] !== "0"
            }
        }
    }
    Timer { interval: 15000; running: true; repeat: true; triggeredOnStart: true; onTriggered: status.running = true }
    // Watch the charger 5 times a second, so the screen reacts at once (system events arrive about 1 s late).
    // The script speaks only on a change: reading the file from here woke the bar 50 times a second.
    Process {
        command: ["setpriv", "--pdeathsig", "TERM", Quickshell.shellPath("charger-watch.sh")]
        running: true
        stdout: SplitParser { onRead: n => { root.charging = n === "1"; root.discharging = !root.charging; status.running = true; settle.restart() } }
    }

    // Spotify is zoomed in when it has the screen to itself, and small in a divided one
    // (its start size, in spotify-launcher.conf, fits small tiles).
    property string spotify: ""    // "<address> big" or "<address> small"
    property double spotifyReady: 0    // when its window has loaded
    function sizeSpotify(clients) {
        const c = clients.find(c => c.class.toLowerCase() === "spotify")
        const next = c ? c.address + (c.size[0] > 1100 && c.size[1] > 600 ? " big" : " small") : ""
        if (next === spotify) return
        // A new window needs time to load before it listens to keys.
        if (c && !spotify.startsWith(c.address)) spotifyReady = Date.now() + 8000
        zoom.interval = Math.max(150, spotifyReady - Date.now())
        spotify = next
        zoom.restart()
    }
    Timer { id: zoom; onTriggered: if (root.spotify) root.run(["python3", Quickshell.shellPath("spotify-zoom.py"), root.spotify.split(" ")[1]]) }

    // Workspace id -> classes of the apps open in it.
    property var apps: ({})
    Process {
        id: clients
        command: ["hyprctl", "clients", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                const out = {}
                const all = JSON.parse(text)
                root.sizeSpotify(all)
                for (const c of all) {
                    const list = out[c.workspace.id] || (out[c.workspace.id] = [])
                    if (c.class && !list.includes(c.class)) list.push(c.class)
                }
                root.apps = out
            }
        }
    }
    // Short delay so a burst of window events causes one read.
    Timer { id: refresh; interval: 80; running: true; onTriggered: clients.running = true }
    // Title changes (terminals do it constantly) never change which apps are where.
    Connections { target: Hyprland; function onRawEvent(event) { if (!event.name.startsWith("windowtitle")) refresh.restart() } }

    // An icon with an optional small value under it.
    component Item_: Column {
        id: it
        property string glyph
        property string value: ""
        property color tint: root.fg
        signal clicked()
        signal scrolled(int step)
        Layout.alignment: Qt.AlignHCenter
        spacing: 4
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: it.glyph
            color: area.containsMouse ? root.accent : it.tint
            font { family: "Symbols Nerd Font Mono"; pixelSize: 18 }
            MouseArea {
                id: area
                anchors.fill: parent
                anchors.margins: -6
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: it.clicked()
                // A mouse wheel sends 120 per notch, a touchpad many small amounts: add them up.
                property int turned: 0
                onWheel: w => {
                    if (turned * w.angleDelta.y < 0) turned = 0    // the other way: forget the leftover
                    turned += w.angleDelta.y
                    const steps = Math.trunc(turned / 120)
                    turned -= steps * 120
                    if (steps) it.scrolled(steps)
                }
            }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: it.value !== ""
            text: it.value
            color: it.tint
            font { pixelSize: 11; bold: true }
        }
    }

    PanelWindow {
        id: sideBar
        anchors { top: true; left: true; bottom: true }
        readonly property real r: 12
        implicitWidth: 40 + r
        exclusiveZone: root.bare ? 0 : 40
        color: "transparent"
        mask: Region { item: root.bare ? null : strip }

        Item {
        width: parent.width; height: parent.height
        x: -width * root.slide

            Rectangle { id: strip; width: 40; height: parent.height; color: root.bg }

            // Inward curves where the bar meets the top and bottom of the screen.
            Repeater {
                model: [false, true]
                Shape {
                    required property bool modelData
                    x: 40
                    y: modelData ? parent.height - 12 : 0
                    width: 12; height: 12
                    preferredRendererType: Shape.CurveRenderer
                    transform: Scale { yScale: modelData ? -1 : 1; origin.y: 6 }
                    ShapePath {
                        fillColor: root.bg
                        strokeColor: "transparent"
                        startX: 0; startY: 0
                        PathLine { x: 12; y: 0 }
                        PathArc { x: 0; y: 12; radiusX: 12; radiusY: 12; direction: PathArc.Counterclockwise }
                        PathLine { x: 0; y: 0 }
                    }
                }
            }

            // Clock, in the middle of the screen height.
            Column {
                anchors.centerIn: strip
                z: 1    // above the icon layout, so the click reaches it
                TapHandler { margin: 8; onTapped: root.show(clockPanel) }
                HoverHandler { margin: 8; cursorShape: Qt.PointingHandCursor }
                Text { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatDateTime(clock.date, "HH"); color: root.fg; font { pixelSize: 16; bold: true } }
                Text { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatDateTime(clock.date, "mm"); color: root.fg; font { pixelSize: 16; bold: true } }
            }

            ColumnLayout {
                anchors { fill: strip; topMargin: 10; bottomMargin: 10 }
                spacing: 12

                // Arch logo: opens the system monitor.
                Text {
                    TapHandler { margin: 6; onTapped: root.show(monitorPanel) }
                    HoverHandler { id: archHover; margin: 6; cursorShape: Qt.PointingHandCursor }
                    Layout.alignment: Qt.AlignHCenter
                    text: root.icon(0xF303)
                    color: archHover.hovered ? root.accent : root.fg
                    font { family: "Symbols Nerd Font Mono"; pixelSize: 22 }
                }

                Item { Layout.fillHeight: true }

                // Proton VPN, shown only while connected. Other apps' tray icons are left out on purpose.
                Repeater {
                    model: SystemTray.items.values.filter(i => root.vpn && /proton/i.test(i.id))
                    // Its connected icon, repainted in the theme's colors (vpn.svg).
                    Image {
                        id: trayItem
                        required property var modelData
                        Layout.alignment: Qt.AlignHCenter
                        Layout.preferredWidth: 20
                        Layout.preferredHeight: 20
                        source: Qt.resolvedUrl("vpn.svg")
                        sourceSize: Qt.size(40, 40)
                        TapHandler {
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            onTapped: (point, button) => {
                                if (button === Qt.LeftButton) return root.toggleVpn()
                                const at = trayItem.mapToItem(null, trayItem.width + 8, 0)
                                trayItem.modelData.display(sideBar, at.x, at.y)
                            }
                        }
                        HoverHandler { cursorShape: Qt.PointingHandCursor }
                    }
                }

                // Notification history. Red with a count when there are unread ones.
                Item_ {
                    glyph: root.icon(0xF009A)
                    tint: notes.unread > 0 && !history.open ? root.accent : root.fg
                    value: notes.unread > 0 && !history.open ? notes.unread : ""
                    onClicked: root.show(history)
                }
                Item_ {    // only while Spotify is running
                    visible: musicPanel.player !== null
                    glyph: root.icon(0xF075A)
                    onClicked: root.show(musicPanel)
                }

                Item_ {
                    glyph: root.icon(root.wifi ? 0xF05A9 : 0xF05AA)
                    tint: root.wifi ? root.fg : root.muted
                    onClicked: root.show(wifiPanel)
                }
                Item_ {
                    readonly property var adapter: Bluetooth.defaultAdapter
                    readonly property bool connected: Bluetooth.devices.values.some(d => d.connected)
                    glyph: root.icon(!adapter?.enabled ? 0xF00B2 : connected ? 0xF00B1 : 0xF00AF)
                    tint: adapter?.enabled ? root.fg : root.muted
                    onClicked: root.show(btPanel)
                }
                Item_ {
                    readonly property bool mute: root.sink?.audio?.muted ?? false
                    readonly property int vol: Math.round((root.sink?.audio?.volume ?? 0) * 100)
                    glyph: root.icon(mute ? 0xF075F : 0xF057E)
                    value: vol
                    tint: mute ? root.muted : root.fg
                    onClicked: root.show(volumePanel)
                    onScrolled: step => { if (root.sink?.audio) root.sink.audio.volume = Math.max(0, Math.min(1, (vol + 5 * step) / 100)) }
                }
                Item_ {
                    visible: root.battery > 0    // no battery, no icon
                    // 0xF007A..0xF0082 are 10%..90%, 0xF0079 is full.
                    glyph: root.icon(root.charging ? 0xF0084 : root.battery >= 95 ? 0xF0079 : 0xF007A + Math.max(0, Math.min(8, Math.floor(root.battery / 10) - 1)))
                    value: root.battery
                    tint: root.battery <= 15 && !root.charging ? root.accent : root.fg
                    onClicked: root.show(batteryPanel)
                }

                Item_ {
                    glyph: root.icon(0xF0425)
                    onClicked: root.show(powerPanel)
                }
            }
        }
    }

    // Workspaces, top center, joined to the screen edge.
    PanelWindow {
        exclusiveZone: root.bare ? 0 : implicitHeight
        // Right margin mirrors the side bar, so the box sits at the screen's true center.
        anchors { top: true; left: true; right: true }
        margins.right: 40
        mask: Region { item: root.bare ? null : box }
        implicitHeight: 32
        color: "transparent"

        // Inward curves at the top make it look poured out of the screen edge.
        Shape {
            id: box
            readonly property real r: 12
            visible: spaces.width > 0
            anchors.horizontalCenter: parent.horizontalCenter
            y: -height * root.slide
            width: spaces.width + 12 + 2 * r
            height: parent.height
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                fillColor: root.bg
                strokeColor: "transparent"
                startX: 0; startY: 0
                PathArc { x: box.r; y: box.r; radiusX: box.r; radiusY: box.r }
                PathLine { x: box.r; y: box.height - box.r }
                PathArc { x: 2 * box.r; y: box.height; radiusX: box.r; radiusY: box.r; direction: PathArc.Counterclockwise }
                PathLine { x: box.width - 2 * box.r; y: box.height }
                PathArc { x: box.width - box.r; y: box.height - box.r; radiusX: box.r; radiusY: box.r; direction: PathArc.Counterclockwise }
                PathLine { x: box.width - box.r; y: box.r }
                PathArc { x: box.width; y: 0; radiusX: box.r; radiusY: box.r }
                PathLine { x: 0; y: 0 }
            }

            Row {
                id: spaces
                anchors.centerIn: parent
                spacing: 4

            // Workspaces with a window, plus the current one (special ones have negative ids).
            Repeater {
                model: {
                    const ids = new Set(Object.keys(root.apps).map(Number).filter(id => id > 0))
                    // The one you are on shows even when empty, and goes when you leave.
                    const here = Hyprland.focusedWorkspace?.id
                    if (here > 0) ids.add(here)
                    return [...ids].sort((a, b) => a - b)
                }
                Rectangle {
                    required property int modelData
                    readonly property bool active: Hyprland.focusedWorkspace?.id === modelData
                    readonly property var list: root.apps[modelData] ?? []
                    implicitWidth: Math.max(24, content.width + 10)
                    implicitHeight: 24
                    radius: 6
                    color: active ? root.accent : "transparent"
                    Row {
                        id: content
                        anchors.centerIn: parent
                        spacing: 4
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: modelData
                            color: root.fg
                            font { pixelSize: 12; bold: true }
                        }
                        Repeater {
                            model: list
                            AppLogo {
                                required property string modelData
                                anchors.verticalCenter: parent.verticalCenter
                                app: modelData
                            }
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Hyprland.dispatch("hl.dsp.focus({ workspace = " + parent.modelData + " })")
                    }
                }
            }
            }
        }
    }
}
