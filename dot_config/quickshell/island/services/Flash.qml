pragma Singleton
import QtQuick
import Quickshell

// Short-lived island content (volume change, new track, ...)
Singleton {
    id: root
    property bool active: false
    property string icon: ""
    property string text: ""
    property real value: -1   // 0..1 shows a progress bar, -1 hides it
    function show(i, t, v) {
        if (!Settings.flash || !warm) return;
        icon = i; text = t; value = v; active = true;
        hide.restart();
    }
    property bool warm: false // ignore the initial values at startup
    Timer { running: true; interval: 2500; onTriggered: root.warm = true }
    Timer { id: hide; interval: 1800; onTriggered: root.active = false }
}
