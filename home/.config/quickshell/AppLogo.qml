// An app logo repainted in the theme's cream, used by the top box and the launcher.
import QtQuick
import QtQuick.Effects
import Quickshell

Item {
    id: root
    property string app    // window class or desktop entry id
    property real size: 16
    property int fallback: 0xF05AF    // symbol for apps without a logo: a window
    readonly property color tint: Theme.fg

    width: size
    height: size

    function path(cls) {
        // Reading the list makes logos update once desktop files finish loading.
        DesktopEntries.applications.values.length
        const entry = DesktopEntries.byId(cls) ?? DesktopEntries.heuristicLookup(cls)
        const own = Quickshell.iconPath((entry?.id ?? cls) + "-themed", true)    // our repainted version, if there is one
        if (own) return own
        return Quickshell.iconPath(entry?.icon || cls.toLowerCase().replace(/ /g, "-"), true) // "" when there is no logo
    }

    // Generic window symbol for apps without a logo.
    Text {
        anchors.centerIn: parent
        visible: !logo.visible
        text: String.fromCodePoint(root.fallback)
        color: root.tint
        font { family: "Symbols Nerd Font Mono"; pixelSize: root.size - 1 }
    }
    Image {
        id: logo
        anchors.fill: parent
        visible: source != ""
        source: root.path(root.app)
        sourceSize: Qt.size(root.size * 2, root.size * 2)
        // logos we already repainted in theme colours (*-themed) keep them
        layer.enabled: !String(source).includes("-themed")
        layer.effect: MultiEffect {
            colorization: 1
            colorizationColor: root.tint
            brightness: 0.1
            contrast: 0.25
        }
    }
}
