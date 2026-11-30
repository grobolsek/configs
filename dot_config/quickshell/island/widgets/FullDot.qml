import QtQuick
import qs.services

// Dot while a maximized/fullscreen window is visible on this monitor.
// Fixed width, so nothing shifts when it appears.
Item {
    required property var bar
    readonly property bool on: Feed.hypr.mons[bar.screen.name]?.full ?? false
    implicitWidth: 10; implicitHeight: 24
    Rectangle {
        anchors.centerIn: parent
        width: 7; height: 7; radius: 4; color: Theme.primary
        scale: parent.on ? 1 : 0
        Behavior on scale { NumberAnimation { duration: 200; easing.type: Easing.OutBack } }
    }
}
