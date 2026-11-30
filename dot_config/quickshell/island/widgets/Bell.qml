import QtQuick
import qs.services

Btn {
    id: root
    required bar
    card: "Notifications"
    onRightClicked: Feed.noctalia(["notification-dnd-toggle"])
    Item {
        width: ic.implicitWidth; height: parent.height
        Icon { id: ic; name: Feed.dnd ? "bell-off" : "bell"; color: Feed.dnd ? Theme.dim : Theme.secondary; height: parent.height }
        Rectangle {
            visible: Notifs.unread > 0 && !Feed.dnd
            x: parent.width - 6; y: 4; width: 7; height: 7; radius: 4
            color: Theme.primary
        }
    }
}
