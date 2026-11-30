import QtQuick
import qs.services

// Icon + thin vertical gauge (like the current sysmon widgets)
Row {
    id: root
    property string icon
    property real value            // 0..1
    property string text: ""
    readonly property color tint: value > 0.85 ? Theme.error : value > 0.7 ? Theme.primary : Theme.fg
    spacing: 4
    height: parent.height
    Icon { name: root.icon; height: parent.height; font.pixelSize: 15; color: root.value > 0.7 ? root.tint : Theme.fg }
    Rectangle {
        width: 4; height: 12; radius: 2
        anchors.verticalCenter: parent.verticalCenter
        color: Theme.containerHigh
        Rectangle {
            anchors.bottom: parent.bottom
            width: 4; radius: 2
            height: Math.max(3, parent.height * Math.min(1, root.value))
            color: root.tint
            Behavior on height { NumberAnimation { duration: 300 } }
        }
    }
    Label { text: root.text; visible: text !== ""; height: parent.height }
}
