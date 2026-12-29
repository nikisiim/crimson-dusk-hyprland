// Clock panel: time, date and a month calendar.
import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io

SidePanel {
    id: win

    readonly property var english: Qt.locale("en_GB")    // weeks start on Monday
    property var now    // the bar's clock
    property date shown: new Date()    // any day in the month on screen
    property var picked: null    // clicked day, null means today
    // "Thursday 31 December · in 6 days"
    function about(d) {
        const t = new Date()
        const n = Math.round((Date.UTC(d.getFullYear(), d.getMonth(), d.getDate()) - Date.UTC(t.getFullYear(), t.getMonth(), t.getDate())) / 86400000)
        const when = n === 1 ? "tomorrow" : n === -1 ? "yesterday" : n > 0 ? "in " + n + " days" : -n + " days ago"
        return english.toString(d, "dddd d MMMM") + " · " + when
    }
    function step(n) { shown = new Date(shown.getFullYear(), shown.getMonth() + n, 1) }

    title: "Calendar"
    centered: true
    implicitHeight: content.implicitHeight + 48 + 2 * r
    onOpenChanged: if (open) { shown = new Date(); picked = null }

    IpcHandler {
        target: "clock"
        function toggle(): void { win.open = !win.open }
    }

    Column {
        id: content
        width: parent.width
        spacing: 8

        Text {
            text: Qt.formatDateTime(now.date, "HH:mm")
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            color: win.fg
            font { pixelSize: 44; bold: true }
        }
        Text {
            text: win.picked ? win.about(win.picked) : win.english.toString(now.date, "dddd d MMMM")
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            color: win.fg
            opacity: 0.75
            font.pixelSize: 13
            bottomPadding: 8
        }
        Rectangle { width: parent.width; height: 1; color: win.surface }

        Item {
            width: parent.width
            height: 26
            Text {
                anchors.centerIn: parent
                text: win.english.toString(win.shown, "MMMM yyyy")
                color: win.fg
                font { pixelSize: 13; bold: true }
            }
            Repeater {
                model: [{ arrow: "‹", step: -1 }, { arrow: "›", step: 1 }]
                Text {
                    required property var modelData
                    x: modelData.step < 0 ? 6 : parent.width - width - 6
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData.arrow
                    color: area.containsMouse ? win.accent : win.fg
                    font { pixelSize: 20; bold: true }
                    MouseArea {
                        id: area
                        anchors.fill: parent
                        anchors.margins: -8
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: win.step(modelData.step)
                    }
                }
            }
        }

        DayOfWeekRow {
            width: parent.width
            locale: win.english
            delegate: Text {
                required property string shortName
                text: shortName.slice(0, 2)
                horizontalAlignment: Text.AlignHCenter
                color: win.fg
                opacity: 0.55
                font.pixelSize: 11
            }
        }
        MonthGrid {
            width: parent.width
            height: 168
            locale: win.english
            month: win.shown.getMonth()
            year: win.shown.getFullYear()
            delegate: Item {
                id: cell
                required property var model
                // Built from the parts, so the time zone cannot shift the day.
                readonly property date day: new Date(win.shown.getFullYear() + (model.month - win.shown.getMonth() === -11 ? 1 : model.month - win.shown.getMonth() === 11 ? -1 : 0), model.month, model.day)
                // Not model.today: Qt works that out only when the month changes, so after midnight it is yesterday.
                readonly property bool today: day.toDateString() === now.date.toDateString()
                readonly property bool picked: win.picked?.toDateString() === day.toDateString()
                HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
                TapHandler {
                    onTapped: {
                        win.picked = cell.today ? null : cell.day
                        if (cell.model.month !== win.shown.getMonth()) win.shown = cell.day
                    }
                }
                // Ring around the clicked day, or the one under the mouse.
                Rectangle {
                    anchors.centerIn: parent
                    width: 24; height: 24; radius: 12
                    color: "transparent"
                    border.width: cell.picked ? 2 : 1
                    border.color: cell.picked ? win.fg : win.surface
                    visible: cell.picked || hover.hovered
                }
                Rectangle {
                    anchors.centerIn: parent
                    width: 24; height: 24; radius: 12
                    color: win.accent
                    visible: cell.today
                }
                Text {
                    anchors.centerIn: parent
                    text: model.day
                    color: win.fg
                    opacity: model.month === win.shown.getMonth() ? 1 : 0.3
                    font { pixelSize: 12; bold: cell.today }
                }
            }
        }
    }
}
