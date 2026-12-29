// While an area screenshot is being selected, popups must not close (the selector takes focus from them).
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    property bool active: false    // popups ignore outside focus
    property bool selecting: false    // popups give up the keyboard, so Esc reaches the selector
    // The keyboard goes back to the popup first; watching for outside focus too early would close it.
    Timer { id: later; interval: 300; onTriggered: active = false }
    IpcHandler {
        target: "shot"
        function hold(): void { later.stop(); active = true; selecting = true }
        function release(): void { selecting = false; later.restart() }
    }
}
