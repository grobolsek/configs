import QtQuick
import QtQuick.Controls.Basic as C
import qs.services

C.Slider {
    id: root
    property color tint: Theme.primary
    padding: 0
    implicitHeight: 18
    stepSize: 0.05          // per wheel step; dragging is not snapped
    wheelEnabled: true
    focusPolicy: Qt.NoFocus
    onPressedChanged: Ui.dragging = pressed
    Component.onDestruction: if (pressed) Ui.dragging = false
    background: Rectangle {
        y: (root.height - height) / 2
        width: root.width; height: 8; radius: 4
        color: Theme.containerHigh
        Rectangle { width: Math.max(8, root.visualPosition * parent.width); height: 8; radius: 4; color: root.tint }
    }
    handle: Rectangle {
        x: root.visualPosition * (root.width - width); y: (root.height - height) / 2
        width: 14; height: 14; radius: 7
        color: Theme.fg
        scale: root.hovered || root.pressed ? 1 : 0
        Behavior on scale { NumberAnimation { duration: 120 } }
    }
    HoverHandler { cursorShape: Qt.PointingHandCursor }
}
