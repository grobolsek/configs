pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// settings.json is watched: edits apply immediately.
Singleton {
    readonly property string mode: a.mode          // "island" or "pills"
    readonly property int hoverDwell: a.hoverDwell
    readonly property int hoverOpen: a.hoverOpen
    readonly property int collapseAfter: a.collapseAfter
    readonly property int cardCloseAfter: a.cardCloseAfter
    readonly property bool flash: a.flash
    readonly property string mainMonitor: a.mainMonitor   // gets all three pills; "" = every monitor
    readonly property bool mainPresent: Quickshell.screens.some(s => s.name === a.mainMonitor)

    function setMode(m) { a.mode = m; file.writeAdapter(); }

    FileView {
        id: file
        path: Quickshell.shellPath("settings.json")
        blockLoading: true
        watchChanges: true
        onFileChanged: reload()
        JsonAdapter {
            id: a
            property string mode: "island"
            property int hoverDwell: 400
            property int hoverOpen: 120
            property int collapseAfter: 10000
            property int cardCloseAfter: 300
            property bool flash: true
            property string mainMonitor: "DP-3"
        }
    }
}
