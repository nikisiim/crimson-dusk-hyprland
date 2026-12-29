// Mini player for Spotify (it talks to Spotify through MPRIS, the standard media player interface).
import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris

SidePanel {
    id: win

    readonly property var player: Mpris.players.values.find(p => p.identity.toLowerCase() === "spotify") ?? null
    readonly property real progress: player?.length > 0 ? Math.min(1, player.position / player.length) : 0

    // Where the time bar is being held (0 to 1), or -1; the bar shows this instead of the song's position.
    property real held: -1
    readonly property real shownProgress: held >= 0 ? held : progress
    title: "Player"
    implicitHeight: 256
    onPlayerChanged: if (!player) open = false

    IpcHandler {
        target: "music"
        function toggle(): void { win.open = !win.open }
    }

    // The position is not announced while a song plays; ask for it.
    Timer { interval: 1000; running: win.open && (win.player?.isPlaying ?? false); repeat: true; onTriggered: win.player.positionChanged() }

    function clock(seconds) {
        const s = Math.floor(seconds || 0)
        return Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0")
    }

    // A round button with one icon.
    component Control: Rectangle {
        id: control
        property int glyph
        property bool active: false
        signal clicked()
        width: 32; height: 32
        radius: 16
        color: over.containsMouse ? win.accent : win.surface
        Text {
            anchors.centerIn: parent
            text: String.fromCodePoint(control.glyph)
            color: control.active && !over.containsMouse ? win.accent : win.fg
            font { family: "Symbols Nerd Font Mono"; pixelSize: 15 }
        }
        MouseArea { id: over; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: control.clicked() }
    }

    Column {
        anchors.bottom: parent.bottom
        width: parent.width
        spacing: 12

        Row {
            spacing: 14

            // The album cover. Click it to bring up Spotify.
            Item {
                width: 104; height: 104
                Image {
                    id: cover
                    visible: false
                    source: win.visible ? win.player?.trackArtUrl ?? "" : ""    // no download while the panel is closed
                    asynchronous: true
                    // The file is 640px: shrink it smoothly, or it looks jagged at this small size.
                    sourceSize: Qt.size(312, 312)
                    mipmap: true
                }
                // Painted straight into a rounded square, which gives smooth corners.
                Shape {
                    anchors.fill: parent
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        strokeColor: "transparent"
                        fillColor: win.surface
                        fillItem: cover.status === Image.Ready ? cover : null
                        // Fits the 312px picture to the 104px square; it is measured in screen pixels.
                        fillTransform: PlanarTransform.fromAffineMatrix(win.devicePixelRatio / 3, 0, 0, win.devicePixelRatio / 3, 0, 0)
                        PathRectangle { width: 104; height: 104; radius: 14 }
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: { win.open = false; Quickshell.execDetached([Quickshell.env("HOME") + "/.config/hypr/spotify-open.sh"]) }
                }
            }

            Column {
                width: 300 - 104 - 14
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4
                Rectangle {
                    width: badge.width + 14; height: 20
                    radius: 10
                    color: win.surface
                    Text { id: badge; anchors.centerIn: parent; text: String.fromCodePoint(0xF04C7) + " Spotify"; color: win.fg; font { family: "Symbols Nerd Font Mono"; pixelSize: 11 } }
                }
                Text { width: parent.width; elide: Text.ElideRight; textFormat: Text.PlainText; text: win.player?.trackTitle || "Nothing playing"; color: win.fg; font { pixelSize: 15; bold: true } }
                Text { width: parent.width; elide: Text.ElideRight; textFormat: Text.PlainText; text: win.player?.trackArtist ?? ""; color: win.fg; opacity: 0.8; font.pixelSize: 12 }
                Text { width: parent.width; elide: Text.ElideRight; textFormat: Text.PlainText; text: win.player?.trackAlbum ?? ""; color: win.fg; opacity: 0.5; font.pixelSize: 11 }
            }
        }

        // Time played, the bar (click or drag to jump), total time.
        Row {
            spacing: 8
            Text { width: 32; text: win.clock(win.held >= 0 ? win.held * (win.player?.length ?? 0) : win.player?.position); color: win.fg; opacity: 0.7; font.pixelSize: 11 }
            Item {
                width: 300 - 2 * 32 - 2 * 8; height: 14
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width; height: 4; radius: 2
                    color: win.surface
                    Rectangle { width: parent.width * win.shownProgress; height: parent.height; radius: 2; color: win.fg }
                }
                Rectangle { x: parent.width * win.shownProgress - 2; width: 4; height: parent.height; radius: 2; color: win.fg }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    preventStealing: true
                    function at(x) { return Math.max(0, Math.min(1, x / width)) }
                    onPressed: m => win.held = at(m.x)
                    onPositionChanged: m => win.held = at(m.x)
                    // Jump once, on release: seeking at every step would stutter the music.
                    onReleased: m => {
                        if (win.player?.canSeek) win.player.position = win.player.length * at(m.x)
                        win.held = -1
                    }
                    onCanceled: win.held = -1
                }
            }
            Text { width: 32; horizontalAlignment: Text.AlignRight; text: win.clock(win.player?.length); color: win.fg; opacity: 0.7; font.pixelSize: 11 }
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 8
            Control {
                glyph: 0xF049D
                active: win.player?.shuffle ?? false
                onClicked: if (win.player) win.player.shuffle = !win.player.shuffle
            }
            Control { glyph: 0xF04AE; onClicked: win.player?.previous() }
            // The big one: play or pause.
            Rectangle {
                width: 64; height: 32
                radius: 11
                color: playArea.containsMouse ? win.accent : win.fg
                Text {
                    anchors.centerIn: parent
                    text: String.fromCodePoint(win.player?.isPlaying ? 0xF03E4 : 0xF040A)
                    color: playArea.containsMouse ? win.fg : win.bg
                    font { family: "Symbols Nerd Font Mono"; pixelSize: 19 }
                }
                MouseArea { id: playArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: win.player?.togglePlaying() }
            }
            Control { glyph: 0xF04AD; onClicked: win.player?.next() }
            // Repeat: off, the whole list, this song.
            Control {
                glyph: win.player?.loopState === MprisLoopState.Track ? 0xF0458 : 0xF0456
                active: win.player !== null && win.player.loopState !== MprisLoopState.None
                onClicked: {
                    if (!win.player) return
                    const s = win.player.loopState
                    win.player.loopState = s === MprisLoopState.None ? MprisLoopState.Playlist : s === MprisLoopState.Playlist ? MprisLoopState.Track : MprisLoopState.None
                }
            }
        }
    }
}
