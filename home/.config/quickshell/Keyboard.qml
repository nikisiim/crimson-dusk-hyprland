// Floating on-screen keyboard (Italian or Russian, and emoji). Drag it by its title. Keys are typed with wtype.
import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

PanelWindow {
    id: win

    readonly property color bg: Theme.bg
    readonly property color surface: Theme.surface
    readonly property color side: "#1b1f2c"
    readonly property color fg: Theme.fg
    readonly property color accent: Theme.accent

    property bool shift: false    // for one key
    property bool caps: false
    property bool ctrl: false     // for one key
    property bool alt: false      // for one key

    // A key is "normal shifted" or a named key.
    property string lang: "IT"
    property bool open: false
    // 0 is below the screen, 1 in place. The calculator's curves (hyprland.lua, specialWorkspace).
    property real shown: 0
    // Set by hand: in a Behavior the curve is read before "open" updates, so hiding got the rising curve.
    NumberAnimation { id: slide; target: win; property: "shown"; easing.type: Easing.BezierSpline }
    property bool placed: false
    function setOpen(value) {
        slide.stop()
        if (!placed) {    // bottom center, once; a binding would undo the dragging when the window reappears
            box.x = (screen.width - box.width) / 2
            box.y = screen.height - box.height - 30
            placed = true
        }
        if (value) {    // never off screen: it may have been left on a bigger screen that is now gone
            box.x = Math.max(0, Math.min(box.x, screen.width - box.width))
            box.y = Math.max(0, Math.min(box.y, screen.height - box.height))
        }
        slide.to = value ? 1 : 0
        slide.duration = value ? 340 : 230    // measured on screen to match the calculator
        slide.easing.bezierCurve = value ? [0.23, 1, 0.32, 1, 1, 1] : [0.65, 0.05, 0.36, 1, 1, 1]
        if (value) calcFront = false    // start in front; the calculator may have moved since
        else stopSearch()
        open = value
        slide.start()
    }
    readonly property var pages: [...Object.keys(layouts), "emoji"]
    readonly property var rows: layouts[lang] ?? []    // none on the emoji page

    // Emoji page: the official list (package unicode-emoji), without the skin tone variants.
    property var groups: []    // [["😀", "😃", …], …] one list per category
    property int group: 0
    property var names: ({})   // emoji -> its English name, for searching
    property bool searching: false    // the search box has the keyboard
    // Every word typed must start a word of the name: "cat" finds "cat face", not "location".
    readonly property var shownEmoji: {
        const words = search.text.toLowerCase().split(" ").filter(Boolean)
        if (!words.length) return groups[group] ?? []
        return [].concat(...groups).filter(e => words.every(w => (" " + names[e]).includes(" " + w)))
    }
    property var counts: ({})  // how often each one was used, saved to a file
    property var frequent: []  // worked out when the page opens, so nothing moves while you click
    onLangChanged: if (lang === "emoji") {
        emojiList.path = "/usr/share/unicode/emoji/emoji-test.txt"    // read once, when first needed
        try { counts = JSON.parse(used.text()) } catch (e) {}    // no file yet
        frequent = Object.keys(counts).sort((a, b) => counts[b] - counts[a]).slice(0, 12)
    } else stopSearch()
    FileView {
        id: emojiList
        onLoaded: {
            const found = {}
            const list = text().split("# group: ").slice(1)
                .map(g => g.split("\n").filter(l => l.includes("; fully-qualified") && !/1F3F[B-F]/.test(l)).map(l => {
                    const m = l.match(/# (\S+) \S+ (.+)/)
                    found[m[1]] = m[2].toLowerCase()
                    return m[1]
                })).filter(g => g.length > 0)
            win.names = found
            win.groups = list
        }
    }
    FileView { id: used; path: Quickshell.statePath("emoji.json"); blockLoading: true; printErrors: false }
    function stopSearch() { searching = false; search.text = "" }
    // After a search the keyboard first has to go back to the window you are writing in.
    Timer { id: later; property string emoji; interval: 150; onTriggered: win.send(emoji) }
    function send(emoji) { Quickshell.execDetached([Quickshell.shellPath("emoji.sh"), emoji]) }
    function pick(emoji) {
        if (!emoji) return
        if (searching) { searching = false; later.emoji = emoji; later.restart() }
        else send(emoji)
        counts[emoji] = (counts[emoji] ?? 0) + 1
        used.setText(JSON.stringify(counts))
    }
    component EmojiCell: Rectangle {
        id: cell
        property string emoji
        property bool on: false
        signal clicked()
        radius: 6
        color: on || over.pressed ? win.accent : over.containsMouse ? win.surface : "transparent"
        Text { anchors.centerIn: parent; text: cell.emoji; font { family: "Noto Color Emoji"; pixelSize: Math.round(cell.height * 0.6) } }
        MouseArea { id: over; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: cell.clicked() }
    }
    readonly property var layouts: ({ IT: [
        ["Esc", "1 !", "2 \"", "3 £", "4 $", "5 %", "6 &", "7 /", "8 (", "9 )", "0 =", "' ?", "ì ^", "⌫"],
        ["Tab", "q", "w", "e", "r", "t", "y", "u", "i", "o", "p", "è é", "+ *"],
        ["Caps", "a", "s", "d", "f", "g", "h", "j", "k", "l", "ò ç", "à °", "ù §", "Enter"],
        ["Shift", "< >", "z", "x", "c", "v", "b", "n", "m", ", ;", ". :", "- _", "↑"],
        ["Ctrl", "Alt", "@ #", "[ {", "Space", "] }", "€ |", "←", "↓", "→"]
    ], RU: [
        ["Esc", "1 !", "2 \"", "3 №", "4 ;", "5 %", "6 :", "7 ?", "8 *", "9 (", "0 )", "- _", "= +", "⌫"],
        ["Tab", "й", "ц", "у", "к", "е", "н", "г", "ш", "щ", "з", "х", "ъ"],
        ["Caps", "ф", "ы", "в", "а", "п", "р", "о", "л", "д", "ж", "э", "ё", "Enter"],
        ["Shift", "я", "ч", "с", "м", "и", "т", "ь", "б", "ю", ". ,", "↑"],
        ["Ctrl", "Alt", "Space", "←", "↓", "→"]
    ] })
    readonly property var named: ({ "Esc": "Escape", "⌫": "BackSpace", "Tab": "Tab", "Enter": "Return", "↑": "Up", "↓": "Down", "←": "Left", "→": "Right", "Space": "space" })
    readonly property var wide: ({ "Space": 5, "⌫": 1.6, "Tab": 1.5, "Caps": 1.7, "Enter": 1.8, "Shift": 2, "Ctrl": 1.5, "Alt": 1.5 })

    function label(key) {
        if (key === "Space") return ""
        if (named[key] || ["Caps", "Shift", "Ctrl", "Alt"].includes(key)) return key
        const [plain, shifted] = key.split(" ")
        if (shift) return shifted ?? plain.toUpperCase()
        return caps && !shifted ? plain.toUpperCase() : plain
    }
    function press(key) {
        if (key === "Shift") { shift = !shift; return }
        if (key === "Caps") { caps = !caps; return }
        if (key === "Ctrl") { ctrl = !ctrl; return }
        if (key === "Alt") { alt = !alt; return }
        const mods = [ctrl && "ctrl", alt && "alt", shift && (named[key] || ctrl || alt) && "shift"].filter(Boolean)
        const text = named[key] ? "" : label(key)
        // Ctrl and Alt shortcuts only work when the letter is sent as a key, not as text. A Russian letter
        // counts as the Latin one in the same place, as on a real keyboard.
        const letter = "qwertyuiopasdfghjklzxcvbnm"["йцукенгшщзфывапролдячсмить".indexOf(text.toLowerCase())] ?? text
        const what = named[key] ? ["-k", named[key]] : (ctrl || alt) && /^[a-z0-9]$/i.test(letter) ? ["-k", letter.toLowerCase()] : ["--", text]
        const held = []
        for (const m of mods) held.push("-M", m)
        Quickshell.execDetached(["wtype", ...held, ...what])
        shift = ctrl = alt = false
    }

    // Calculator in front: this window is always above ordinary windows, so instead of going behind
    // the calculator the keyboard gets a hole in its shape. A click on either one picks the front one.
    property bool calcFront: false
    property rect calc    // where the calculator is, in this window's coordinates
    property bool clicked: false
    Process {
        id: look
        command: ["sh", "-c", "printf '[%s,%s,%s]' \"$(hyprctl cursorpos -j)\" \"$(hyprctl clients -j)\" \"$(hyprctl monitors -j)\""]
        stdout: StdioCollector { onStreamFinished: win.arrange(...JSON.parse(text)) }
    }
    // While in front, follow it: it may be dragged, hidden or closed.
    Timer { interval: 150; repeat: true; running: win.open && win.calcFront; onTriggered: look.running = true }
    function arrange(cursor, clients, monitors) {
        const click = clicked
        clicked = false
        const m = monitors.find(m => m.name === screen.name)
        const c = clients.find(c => c.class === "org.gnome.Calculator")
        if (!open || !m) { calcFront = false; return }
        const k = win.width / (m.width / m.scale)    // Hyprland's units to ours
        const x = (cursor.x - m.x) * k, y = (cursor.y - m.y) * k
        const onBox = x >= box.x && x < box.x + box.width && y >= box.y && y < box.y + box.height
        if (click && !onBox) searching = false    // back to the window you clicked
        if (!c || m.specialWorkspace.name !== "special:calculator") { calcFront = false; return }
        calc = Qt.rect((c.at[0] - m.x - 2) * k, (c.at[1] - m.y - 2) * k, (c.size[0] + 4) * k, (c.size[1] + 4) * k)    // 2: its border
        if (!click) return
        const onCalc = x >= calc.x && x < calc.x + calc.width && y >= calc.y && y < calc.y + calc.height
        if (onCalc && !onBox) calcFront = true
        else if (onBox && !onCalc) calcFront = false
    }

    // hyprland.lua asks this for Super+C and for resizing windows by their edge.
    readonly property bool hasMouse: open && (mouse.hovered || searching)
    onHasMouseChanged: Quickshell.execDetached(["hyprctl", "eval", "KeyboardHas = " + hasMouse])
    Component.onCompleted: hasMouseChanged()    // a restarted bar must not leave an old answer behind
    IpcHandler {
        target: "keyboard"
        function clicked(): void { win.clicked = true; look.running = true }    // from hyprland.lua
        function toggle(): void { win.setOpen(!win.open) }
    }

    visible: open || shown > 0
    // Covers the screen and never moves; only the box inside it does, so dragging stays steady.
    anchors { top: true; bottom: true; left: true; right: true }
    // Clicks elsewhere go to the windows below. Not "item: box": that is read while the box is still
    // slid off the screen and not updated afterwards, so the keyboard ignored the mouse.
    // While the title is held, the whole screen: the pointer can run ahead of the box without losing it.
    mask: Region {
        x: title.pressed ? 0 : box.x
        y: title.pressed ? 0 : box.y
        width: title.pressed ? win.width : box.width
        height: title.pressed ? win.height : box.height
        Region {    // the hole: clicks there reach the calculator
            intersection: Intersection.Subtract
            x: win.calc.x; y: win.calc.y
            width: win.calcFront && !title.pressed ? win.calc.width : 0
            height: win.calc.height
        }
    }
    Item {
        id: hole
        width: box.width; height: box.height
        visible: false
        layer.enabled: true
        Rectangle { x: win.calc.x - box.x; y: win.calc.y - box.y; width: win.calc.width; height: win.calc.height; radius: 10 }
    }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "keyboard"    // Super+C looks for this in hyprland.lua
    // Never take the keyboard, except for the emoji search: the text must go to the window you are writing in.
    WlrLayershell.keyboardFocus: open && searching ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    color: "transparent"

    Rectangle {
        id: box
        width: 640
        height: 250
        // A shift on top of its own position, so dragging keeps working.
        transform: Translate { y: (1 - win.shown) * (win.screen.height - box.y) }
        radius: 12
        color: win.bg
        border { color: win.accent; width: 1 }
        HoverHandler { id: mouse }
        layer.enabled: win.calcFront
        layer.effect: MultiEffect { maskEnabled: true; maskInverted: true; maskThresholdMin: 0.5; maskSource: hole }

        MouseArea {
            id: title
            width: parent.width
            height: 30
            cursorShape: Qt.SizeAllCursor
            drag {
                target: box
                minimumX: 0; maximumX: win.width - box.width
                minimumY: 0; maximumY: win.height - box.height
                threshold: 0
            }
        }
        Text { x: 12; y: 8; text: "Keyboard"; color: win.fg; font { pixelSize: 12; bold: true } }
        Row {
            x: 90; y: 5
            spacing: 4
            Repeater {
                model: win.pages
                Rectangle {
                    id: chip
                    required property string modelData
                    width: 34; height: 20
                    radius: 5
                    color: win.lang === modelData ? win.accent : win.surface
                    Text { anchors.centerIn: parent; text: chip.modelData === "emoji" ? String.fromCodePoint(0xF01F2) : chip.modelData
                        color: win.fg
                        font { family: chip.modelData === "emoji" ? "Symbols Nerd Font Mono" : Qt.application.font.family; pixelSize: chip.modelData === "emoji" ? 14 : 11; bold: true }
                    }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.lang = chip.modelData }
                }
            }
        }
        Text {
            anchors { right: parent.right; rightMargin: 12 }
            y: 7
            text: "✕"
            color: close.containsMouse ? win.accent : win.fg
            font { pixelSize: 13; bold: true }
            MouseArea { id: close; anchors.fill: parent; anchors.margins: -6; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: win.setOpen(false) }
        }

        // Emoji page: categories in the title, your most used ones, then the category's emoji.
        Row {
            visible: win.lang === "emoji"
            anchors { right: parent.right; rightMargin: 44 }
            y: 3
            spacing: 4
            Repeater {
                model: win.groups
                EmojiCell {
                    required property var modelData
                    required property int index
                    width: 28; height: 24
                    emoji: modelData[0]
                    on: win.group === index && search.text === ""
                    onClicked: { win.stopSearch(); win.group = index; grid.positionViewAtBeginning() }
                }
            }
        }
        Item {
            visible: win.lang === "emoji"
            x: 8; y: 32
            width: box.width - 16; height: box.height - 40
            Text {
                visible: win.frequent.length === 0
                height: 38; verticalAlignment: Text.AlignVCenter
                text: "The emoji you use most will appear here"
                color: win.fg; opacity: 0.6
                font.pixelSize: 12
            }
            Row {
                Repeater {
                    model: win.frequent
                    EmojiCell { required property string modelData; width: 39; height: 38; emoji: modelData; onClicked: win.pick(emoji) }
                }
            }
            Rectangle {    // search box, cream like the launcher's
                anchors.right: parent.right
                y: 5
                width: 148; height: 28
                radius: 8
                color: win.fg
                border { width: win.searching ? 2 : 0; color: win.accent }
                Text { x: 10; anchors.verticalCenter: parent.verticalCenter; visible: search.text === ""; text: "Search…"; color: "#5a6468"; font.pixelSize: 12 }
                TextInput {
                    id: search
                    anchors { fill: parent; leftMargin: 10; rightMargin: 10 }
                    verticalAlignment: TextInput.AlignVCenter
                    clip: true
                    color: win.bg
                    selectionColor: win.accent
                    font { pixelSize: 12; bold: true }
                    onTextChanged: grid.positionViewAtBeginning()
                    onAccepted: win.pick(win.shownEmoji[0])    // Enter takes the first one
                    Keys.onEscapePressed: win.stopSearch()
                }
                MouseArea { anchors.fill: parent; cursorShape: Qt.IBeamCursor; onClicked: { win.searching = true; search.forceActiveFocus(); search.selectAll() } }
            }
            Text { anchors.centerIn: grid; visible: win.groups.length > 0 && win.shownEmoji.length === 0; text: "Nothing found"; color: win.fg; opacity: 0.6; font.pixelSize: 12 }
            Rectangle { y: 41; width: parent.width; height: 1; color: win.surface }
            GridView {
                id: grid
                y: 45
                width: parent.width; height: parent.height - y
                clip: true
                cellWidth: 39; cellHeight: 38
                model: win.shownEmoji
                delegate: EmojiCell { required property string modelData; width: 39; height: 38; emoji: modelData; onClicked: win.pick(emoji) }
                WheelHandler {    // as in the launcher: Qt's own wheel scrolling is slow
                    acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                    onWheel: e => grid.contentY = Math.max(0, Math.min(Math.max(0, grid.contentHeight - grid.height), grid.contentY - e.angleDelta.y * 0.5))
                }
            }
        }

        Column {
            x: 8; y: 30
            spacing: 4
            Repeater {
                model: win.rows
                Row {
                    id: line
                    required property var modelData
                    readonly property real units: modelData.reduce((sum, k) => sum + (win.wide[k] ?? 1), 0)
                    spacing: 4
                    Repeater {
                        model: line.modelData
                        Rectangle {
                            id: cap
                            required property string modelData
                            readonly property bool held: (modelData === "Shift" && win.shift) || (modelData === "Caps" && win.caps)
                                || (modelData === "Ctrl" && win.ctrl) || (modelData === "Alt" && win.alt)
                            // Every row fills the same width.
                            width: (box.width - 16 - 4 * (line.modelData.length - 1)) * (win.wide[modelData] ?? 1) / line.units
                            height: 38
                            radius: 6
                            color: tap.pressed || held ? win.accent : (win.named[modelData] && modelData !== "Space") || ["Caps", "Shift", "Ctrl", "Alt"].includes(modelData) ? win.side : win.surface
                            Text {
                                anchors.centerIn: parent
                                text: win.label(cap.modelData)
                                color: win.fg
                                font { pixelSize: 13; bold: true }
                            }
                            MouseArea { id: tap; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.press(cap.modelData) }
                        }
                    }
                }
            }
        }
    }
}
