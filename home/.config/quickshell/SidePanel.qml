// A panel growing out of the side bar; every popup that opens from the bar is one.
import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland

PanelWindow {
    id: win

    readonly property color bg: Theme.bg
    readonly property color surface: Theme.surface
    readonly property color fg: Theme.fg
    readonly property color accent: Theme.accent
    readonly property real r: 16

    property var bar    // the side bar: clicks on it must not count as "outside"
    property bool open: false
    property bool centered: false    // half way up the side bar, not in the bottom corner
    property bool top: false    // top left corner instead: same shape, upside down
    property string title
    property string action: ""    // optional button in the top right
    signal actionClicked()
    default property alias content: body.data

    onOpenChanged: if (open) panel.forceActiveFocus()

    visible: open || panel.x > -panel.width
    anchors { top: win.top; bottom: !win.centered && !win.top; left: true }
    margins.left: 40
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    // Take the keyboard while open, so Esc reaches the panel.
    WlrLayershell.keyboardFocus: open && !Shot.selecting ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    implicitWidth: 320 + r
    implicitHeight: 400 + r
    color: "transparent"

    HyprlandFocusGrab {
        windows: [win, win.bar]
        active: win.open && !Shot.active
        onCleared: win.open = false
    }

    Item {
        id: panel
        Keys.onEscapePressed: win.open = false
        // Own size, not the window's: that one is unset while hidden.
        width: win.implicitWidth
        height: win.implicitHeight
        x: win.open ? 0 : -width
        Behavior on x { NumberAnimation { duration: win.open ? 380 : 240; easing.type: win.open ? Easing.OutQuint : Easing.InCubic } }

        // Joined to the side bar and the bottom edge, with inward curves at both joints.
        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            transform: Scale { yScale: win.top ? -1 : 1; origin.y: panel.height / 2 }
            ShapePath {
                fillColor: win.bg
                strokeColor: "transparent"
                startX: 0; startY: 0
                PathArc { x: win.r; y: win.r; radiusX: win.r; radiusY: win.r; direction: PathArc.Counterclockwise }
                PathLine { x: panel.width - 2 * win.r; y: win.r }
                PathArc { x: panel.width - win.r; y: 2 * win.r; radiusX: win.r; radiusY: win.r }
                PathLine { x: panel.width - win.r; y: panel.height - (win.centered ? 2 : 1) * win.r }
                PathArc {
                    x: win.centered ? panel.width - 2 * win.r : panel.width
                    y: win.centered ? panel.height - win.r : panel.height
                    radiusX: win.r; radiusY: win.r
                    direction: win.centered ? PathArc.Clockwise : PathArc.Counterclockwise
                }
                PathLine { x: win.centered ? win.r : 0; y: win.centered ? panel.height - win.r : panel.height }
                PathArc { x: 0; y: panel.height; radiusX: win.r; radiusY: win.r; direction: PathArc.Counterclockwise }
                PathLine { x: 0; y: 0 }
            }
        }

        Text {
            id: heading
            x: 10; y: win.top ? 10 : win.r + 10
            text: win.title
            color: win.fg
            font { pixelSize: 14; bold: true }
        }
        Text {
            anchors { right: body.right; verticalCenter: heading.verticalCenter }
            visible: win.action !== ""
            text: win.action
            color: button.containsMouse ? win.accent : win.fg
            font { pixelSize: 12; bold: true }
            MouseArea {
                id: button
                anchors.fill: parent
                anchors.margins: -6
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: win.actionClicked()
            }
        }

        Item {
            id: body
            anchors { fill: parent; topMargin: win.top ? 38 : win.r + 38; leftMargin: 10; rightMargin: win.r + 10; bottomMargin: 10 + (win.centered || win.top ? win.r : 0) }
        }
    }
}
