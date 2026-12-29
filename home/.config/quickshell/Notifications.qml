// Notification pop-ups growing out of the top right corner. Click one to close it.
import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Notifications

PanelWindow {
    id: win

    readonly property color bg: Theme.bg
    readonly property color surface: Theme.surface
    readonly property color fg: Theme.fg
    readonly property color accent: Theme.accent
    readonly property real r: 12
    readonly property bool open: server.trackedNotifications.values.length > 0

    // Newest first, saved to a file: it stays after power off, until "Clear all".
    // Only the newest 500, with long texts cut, so a flood cannot fill the memory or the disk.
    property var history: []
    FileView { id: saved; path: Quickshell.statePath("notifications.json"); blockLoading: true; printErrors: false }
    Component.onCompleted: {
        try { history = JSON.parse(saved.text()) } catch (e) {}    // no file yet
        loaded = true
    }
    // Not before loading, or the empty start value would overwrite the file.
    property bool loaded: false
    onHistoryChanged: if (loaded) saved.setText(JSON.stringify(history))
    property int unread: 0

    NotificationServer {
        id: server
        imageSupported: true
        onNotification: n => {
            n.tracked = true
            const read = () => ({ app: (n.desktopEntry || n.appName).slice(0, 200), summary: n.summary.slice(0, 200), body: n.body.slice(0, 2000),
                                  urgent: n.urgency === NotificationUrgency.Critical,
                                  time: Qt.formatDateTime(new Date(), "d MMM HH:mm") })
            let entry = read()
            win.history = [entry, ...win.history].slice(0, 500)
            win.unread++
            // An app may change a message that is still on screen: keep its latest text.
            const update = () => {
                const old = entry
                entry = read()
                win.history = win.history.map(e => e === old ? entry : e)
            }
            n.summaryChanged.connect(update)
            n.bodyChanged.connect(update)
            // At most 5 on screen; the rest are in the history. Urgent ones leave last.
            const shown = server.trackedNotifications.values.filter(o => o !== n)
            if (shown.length >= 5) (shown.find(o => o.urgency !== NotificationUrgency.Critical) ?? shown[0]).expire()
        }
    }

    visible: open || panel.x < panel.width
    anchors { top: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    implicitWidth: 250 + r
    implicitHeight: panel.height
    color: "transparent"

    Item {
        id: panel
        width: 250 + win.r
        // Holds its last size while sliding away.
        property real full: 0
        height: full
        Binding on full { when: win.open; value: list.height + 12 + win.r; restoreMode: Binding.RestoreNone }

        x: win.open ? 0 : width
        Behavior on x { NumberAnimation { duration: win.open ? 380 : 240; easing.type: win.open ? Easing.OutQuint : Easing.InCubic } }

        // Joined to the top and right edges, with inward curves at both joints.
        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                fillColor: win.bg
                strokeColor: "transparent"
                startX: 0; startY: 0
                PathLine { x: panel.width; y: 0 }
                PathLine { x: panel.width; y: panel.height }
                PathArc { x: panel.width - win.r; y: panel.height - win.r; radiusX: win.r; radiusY: win.r; direction: PathArc.Counterclockwise }
                PathLine { x: 2 * win.r; y: panel.height - win.r }
                PathArc { x: win.r; y: panel.height - 2 * win.r; radiusX: win.r; radiusY: win.r }
                PathLine { x: win.r; y: win.r }
                PathArc { x: 0; y: 0; radiusX: win.r; radiusY: win.r; direction: PathArc.Counterclockwise }
            }
        }

        Column {
            id: list
            x: win.r + 6
            y: 6
            width: panel.width - win.r - 12
            spacing: 4

            Repeater {
                model: server.trackedNotifications
                Rectangle {
                    id: card
                    required property var modelData
                    readonly property bool urgent: modelData.urgency === NotificationUrgency.Critical
                    width: list.width
                    height: Math.max(text.height, 22) + 10
                    radius: 8
                    color: win.surface
                    border { width: urgent ? 2 : 0; color: win.accent }

                    // Urgent ones stay until clicked.
                    // A changed message gets its 5 seconds again.
                    property bool changed: false
                    function again() { changed = true; changed = false }
                    Connections { target: card.modelData; function onSummaryChanged() { card.again() } function onBodyChanged() { card.again() } }
                    Timer { running: !card.urgent && !area.containsMouse && !card.changed; interval: 5000; onTriggered: card.modelData.expire() }

                    Image {
                        id: picture
                        x: 6; y: 5; width: 22; height: 22
                        visible: card.modelData.image !== ""
                        source: card.modelData.image
                        sourceSize: Qt.size(44, 44)
                        fillMode: Image.PreserveAspectCrop
                    }
                    AppLogo {
                        anchors.centerIn: picture
                        visible: !picture.visible
                        app: card.modelData.desktopEntry || card.modelData.appName
                        fallback: 0xF0369    // message bubble
                        size: 18
                    }
                    Column {
                        id: text
                        x: 34; y: 5
                        width: card.width - 40
                        spacing: 0
                        Text {
                            width: parent.width
                            text: card.modelData.summary.slice(0, 200)
                            textFormat: Text.PlainText
                            maximumLineCount: 1
                            elide: Text.ElideRight
                            color: win.fg
                            font { pixelSize: 11; bold: true }
                        }
                        Text {
                            width: parent.width
                            visible: text !== ""
                            text: card.modelData.body.slice(0, 2000)
                            textFormat: Text.PlainText
                            wrapMode: Text.Wrap
                            maximumLineCount: 2
                            elide: Text.ElideRight
                            color: win.fg
                            opacity: 0.75
                            font.pixelSize: 10
                        }
                    }
                    MouseArea {
                        id: area
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: card.modelData.dismiss()
                    }
                }
            }
        }
    }
}
