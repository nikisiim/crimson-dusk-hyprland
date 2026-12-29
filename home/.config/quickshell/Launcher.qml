// App launcher rising from the bottom edge. Toggle: qs ipc call launcher toggle
import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland

PanelWindow {
    id: win

    readonly property color bg: Theme.bg
    readonly property color surface: Theme.surface
    readonly property color fg: Theme.fg
    readonly property color muted: Theme.muted
    readonly property color accent: Theme.accent
    readonly property real r: 16

    // Rarely used entries, by desktop file name. Delete one to show it again.
    readonly property var hidden: ["xfce4-about", "qv4l2", "qvidcap",
        "thunar-bulk-rename", "thunar-settings", "uuctl", "cups",
        "cmake-gui", "lstopo", "vim", "bastet", "btop",
        "qt6ct", "system-config-printer", "nm-connection-editor", "blueman-adapters", "blueman-manager",
        "com.rtosta.zapzap.nogpu"]

    // Names that start with the search come first.
    readonly property var results: {
        const q = search.text.toLowerCase()
        const rank = e => e.name.toLowerCase().startsWith(q) || e.id.toLowerCase().startsWith(q) ? 0 : 1
        return DesktopEntries.applications.values
            .filter(e => !e.noDisplay && !hidden.includes(e.id) && (e.name + " " + e.genericName + " " + e.id + " " + (e.keywords || []).join(" ")).toLowerCase().includes(q))
            .sort((a, b) => rank(a) - rank(b) || a.name.localeCompare(b.name))
    }

    function launch(entry) {
        if (!entry) return
        Quickshell.execDetached({
            command: entry.runInTerminal ? ["ghostty", "-e", ...entry.command] : entry.command,
            workingDirectory: entry.workingDirectory,
            environment: { QT_SCALE_FACTOR: null }    // apps keep their own size
        })
        open = false
    }

    IpcHandler {
        target: "launcher"
        function toggle(): void { win.open = !win.open }
    }

    property bool open: false
    visible: open || panel.y < implicitHeight
    onOpenChanged: if (open) { search.text = ""; list.currentIndex = 0; list.positionViewAtBeginning(); search.forceActiveFocus() }

    anchors.bottom: true
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: open && !Shot.selecting ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    implicitWidth: 420 + 2 * r
    implicitHeight: 340
    color: "transparent"

    // Clicking anywhere else closes it.
    HyprlandFocusGrab {
        windows: [win]
        active: win.open && !Shot.active
        onCleared: win.open = false
    }

    Item {
        id: panel
        width: parent.width
        height: parent.height
        y: win.open ? 0 : win.implicitHeight
        Behavior on y { NumberAnimation { duration: win.open ? 380 : 240; easing.type: win.open ? Easing.OutQuint : Easing.InCubic } }

        // Same poured-from-the-edge shape as the top box, upside down.
        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                fillColor: win.bg
                strokeColor: "transparent"
                startX: 0; startY: panel.height
                PathArc { x: win.r; y: panel.height - win.r; radiusX: win.r; radiusY: win.r; direction: PathArc.Counterclockwise }
                PathLine { x: win.r; y: win.r }
                PathArc { x: 2 * win.r; y: 0; radiusX: win.r; radiusY: win.r }
                PathLine { x: panel.width - 2 * win.r; y: 0 }
                PathArc { x: panel.width - win.r; y: win.r; radiusX: win.r; radiusY: win.r }
                PathLine { x: panel.width - win.r; y: panel.height - win.r }
                PathArc { x: panel.width; y: panel.height; radiusX: win.r; radiusY: win.r; direction: PathArc.Counterclockwise }
                PathLine { x: 0; y: panel.height }
            }
        }

        ListView {
            id: list
            anchors { left: parent.left; right: parent.right; top: parent.top; bottom: box.top; margins: 12; leftMargin: win.r + 12; rightMargin: win.r + 12 }
            clip: true
            spacing: 2
            model: win.results
            onModelChanged: currentIndex = 0
            keyNavigationWraps: true    // past the last app goes to the first, and back
            highlightMoveDuration: 160
            highlightResizeDuration: 0
            highlight: Rectangle { radius: 8; color: win.accent }
            // Qt's own wheel scrolling is slow: a bit more than one app per wheel step instead.
            WheelHandler {
                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                onWheel: e => list.contentY = Math.max(list.originY, Math.min(list.originY + Math.max(0, list.contentHeight - list.height), list.contentY - e.angleDelta.y * 0.5))
            }
            delegate: Rectangle {
                required property var modelData
                required property int index
                width: list.width
                height: 40
                radius: 8
                color: "transparent"
                AppLogo {
                    id: logo
                    anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter }
                    app: parent.modelData.id
                    size: 22
                }
                Text {
                    anchors { left: logo.right; leftMargin: 12; right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
                    text: parent.modelData.name
                    elide: Text.ElideRight
                    color: win.fg
                    font { pixelSize: 13; bold: true }
                }
                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onPositionChanged: list.currentIndex = parent.index
                    onClicked: win.launch(parent.modelData)
                }
            }
        }

        Rectangle {
            id: box
            anchors { left: list.left; right: list.right; bottom: parent.bottom; bottomMargin: 12 }
            height: 38
            radius: 10
            color: win.fg
            Text {
                anchors { left: parent.left; leftMargin: 12; verticalCenter: parent.verticalCenter }
                visible: search.text === ""
                text: "Search apps…"
                color: "#5a6468"
                font.pixelSize: 13
            }
            TextInput {
                id: search
                anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                color: win.bg
                selectionColor: win.accent
                font { pixelSize: 13; bold: true }
                Keys.onEscapePressed: win.open = false
                Keys.onUpPressed: list.decrementCurrentIndex()
                Keys.onDownPressed: list.incrementCurrentIndex()
                onAccepted: win.launch(win.results[list.currentIndex])
            }
        }
    }
}
