// Volume panel: speaker and microphone sliders, and which device to use.
import QtQuick
import Quickshell.Io
import Quickshell.Services.Pipewire

SidePanel {
    id: win

    readonly property var nodes: Pipewire.nodes.values.filter(n => n.audio && !n.isStream)
    // Apps that are playing sound right now.
    readonly property var apps: Pipewire.nodes.values.filter(n => n.audio && n.isStream && n.isSink)
    PwObjectTracker { objects: win.nodes.concat(win.apps) }

    title: "Volume"

    IpcHandler {
        target: "volume"
        function toggle(): void { win.open = !win.open }
    }

    // A title, the device in use (click to pick another), and a slider.
    component Section: Column {
        id: section
        property string label
        property var node        // what the slider controls
        property var choices: [] // devices to pick from; none for apps
        property int glyph
        property int mutedGlyph
        property bool expanded: false
        signal chosen(var device)
        readonly property bool muted: node?.audio?.muted ?? false
        readonly property real level: node?.audio?.volume ?? 0
        function nameOf(n) { return (n?.description || n?.name || "").replace("Built-in Audio ", "") }
        width: parent.width
        spacing: 4

        Item {
            width: parent.width
            height: 16
            Text {
                id: name
                width: Math.min(implicitWidth, parent.width)
                text: section.label
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: win.fg
                font { pixelSize: 12; bold: true }
            }
            Text {
                anchors { left: name.right; leftMargin: 12; right: parent.right; verticalCenter: name.verticalCenter }
                visible: section.choices.length > 0
                horizontalAlignment: Text.AlignRight
                text: section.nameOf(section.node) + (section.expanded ? "  ▴" : "  ▾")
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: win.fg
                opacity: pick.containsMouse ? 1 : 0.6
                font.pixelSize: 11
                MouseArea {
                    id: pick
                    anchors.fill: parent
                    anchors.margins: -5
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: section.expanded = !section.expanded
                }
            }
        }
        Repeater {
            model: section.expanded ? section.choices : []
            Rectangle {
                id: choice
                required property var modelData
                readonly property bool current: section.node?.id === modelData.id
                width: section.width
                height: 26
                radius: 6
                color: area.containsMouse ? win.surface : "transparent"
                Rectangle { x: 8; anchors.verticalCenter: parent.verticalCenter; width: 6; height: 6; radius: 3; color: win.accent; visible: choice.current }
                Text {
                    anchors { left: parent.left; leftMargin: 22; right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                    text: section.nameOf(choice.modelData)
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    color: win.fg
                    font.pixelSize: 11
                }
                MouseArea {
                    id: area
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: { section.chosen(choice.modelData); section.expanded = false }
                }
            }
        }
        Item {
            width: parent.width
            height: 22
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: String.fromCodePoint(section.muted ? section.mutedGlyph : section.glyph)
                color: mute.containsMouse || section.muted ? win.accent : win.fg
                font { family: "Symbols Nerd Font Mono"; pixelSize: 16 }
                MouseArea {
                    id: mute
                    anchors.fill: parent
                    anchors.margins: -5
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: if (section.node?.audio) section.node.audio.muted = !section.muted
                }
            }
            Rectangle {
                id: track
                x: 28
                width: parent.width - 64
                height: 6
                radius: 3
                anchors.verticalCenter: parent.verticalCenter
                color: win.surface
                Rectangle { width: parent.width * Math.min(1, section.level); height: parent.height; radius: 3; color: section.muted ? win.fg : win.accent; opacity: section.muted ? 0.35 : 1 }
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -8
                    preventStealing: true    // or a slightly slanted drag scrolls the panel instead
                    cursorShape: Qt.PointingHandCursor
                    function set(x) { if (section.node?.audio) section.node.audio.volume = Math.max(0, Math.min(1, (x - 8) / track.width)) }
                    onPressed: e => set(e.x)
                    onPositionChanged: e => set(e.x)
                }
            }
            Text {
                anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                text: Math.round(section.level * 100)
                color: win.fg
                opacity: 0.75
                font.pixelSize: 11
            }
        }
    }

    component Divider: Rectangle { width: parent.width; height: 1; color: win.surface }

    Flickable {
        anchors.fill: parent
        contentHeight: sections.height
        clip: true
        Column {
            id: sections
            width: parent.width
            spacing: 12
            Section {
                label: "Speakers"
                node: Pipewire.defaultAudioSink
                choices: win.nodes.filter(n => n.isSink)
                glyph: 0xF057E
                mutedGlyph: 0xF075F
                onChosen: device => Pipewire.preferredDefaultAudioSink = device
            }
            Section {
                label: "Microphone"
                node: Pipewire.defaultAudioSource
                choices: win.nodes.filter(n => !n.isSink)
                glyph: 0xF036C
                mutedGlyph: 0xF036D
                onChosen: device => Pipewire.preferredDefaultAudioSource = device
            }
            Divider {}
            Text {
                visible: win.apps.length === 0
                text: "No app is playing sound"
                color: win.fg
                opacity: 0.6
                font.pixelSize: 11
            }
            Repeater {
                model: win.apps
                Section {
                    required property var modelData
                    label: modelData.properties["application.name"] || modelData.description || modelData.name
                    node: modelData
                    glyph: 0xF057E
                    mutedGlyph: 0xF075F
                }
            }
        }
    }
}
