import QtQuick
import QtQuick.Controls.Basic as C
import qs.services

C.ProgressBar {
    id: root
    property color tint: value > 0.85 ? Theme.error : Theme.primary
    padding: 0
    implicitHeight: 6
    background: Rectangle { radius: height / 2; color: Theme.containerHigh }
    contentItem: Item {
        Rectangle {
            width: Math.max(height, root.visualPosition * parent.width); height: parent.height; radius: height / 2
            color: root.tint
            Behavior on width { NumberAnimation { duration: 200 } }
        }
    }
}
