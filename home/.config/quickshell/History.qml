// Notification history. Opened by the bell.
import QtQuick
import Quickshell
import Quickshell.Io

SidePanel {
    id: win

    property var store    // the Notifications window, which keeps the list

    title: "Notifications"
    action: store.history.length > 0 ? "Clear all" : ""
    onActionClicked: store.history = []
    onOpenChanged: store.unread = 0    // on closing too: what arrived meanwhile was on screen

    IpcHandler {
        target: "history"
        function toggle(): void { win.open = !win.open }
    }

    Text {
        anchors.centerIn: parent
        visible: win.store.history.length === 0
        text: "Nothing yet"
        color: win.fg
        opacity: 0.6
        font.pixelSize: 12
    }

    ListView {
        id: list
        anchors.fill: parent
        clip: true
        spacing: 6
        model: ScriptModel { values: win.store.history }    // changes only what differs, so your place and the open message stay
        delegate: Rectangle {
            id: card
            required property var modelData
            width: list.width
            height: text.height + 16
            radius: 10
            color: win.surface
            border { width: modelData.urgent ? 2 : 0; color: win.accent }

            // Long messages are cut at two lines; a click shows all of it.
            property bool full: false
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: card.full = !card.full
            }

            AppLogo { x: 8; y: 8; app: card.modelData.app; size: 22; fallback: 0xF0369 }    // message bubble
            Column {
                id: text
                x: 40; y: 8
                width: card.width - 48
                spacing: 2
                Text {
                    width: parent.width
                    text: card.modelData.time + "  " + card.modelData.summary
                    textFormat: Text.PlainText
                    wrapMode: card.full ? Text.Wrap : Text.NoWrap
                    maximumLineCount: card.full ? 1000 : 1
                    elide: Text.ElideRight
                    color: win.fg
                    font { pixelSize: 12; bold: true }
                }
                Text {
                    width: parent.width
                    visible: text !== ""
                    text: card.modelData.body
                    textFormat: Text.PlainText
                    wrapMode: Text.Wrap
                    maximumLineCount: card.full ? 1000 : 2
                    elide: Text.ElideRight
                    color: win.fg
                    opacity: 0.75
                    font.pixelSize: 11
                }
            }
        }
    }
}
