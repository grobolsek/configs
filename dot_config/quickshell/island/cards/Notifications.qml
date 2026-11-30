import QtQuick
import QtQuick.Controls.Basic as C
import qs.services
import qs.widgets

Column {
    id: root
    width: 360
    spacing: 8
    Component.onCompleted: Notifs.unread = 0
    Connections { target: Notifs; function onListChanged() { Notifs.unread = 0; } }  // seen while open

    Item {
        width: parent.width; height: 26
        Label { x: 4; height: 26; text: "Notifications"; font.bold: true }
        Row {
            anchors.right: parent.right
            Btn { onClicked: Feed.noctalia(["notification-dnd-toggle"]); Icon { name: Feed.dnd ? "bell-off" : "bell"; color: Feed.dnd ? Theme.error : Theme.dim; height: parent.height } }
            Btn { visible: Notifs.list.length > 0; onClicked: Notifs.clear(); Icon { name: "trash"; color: Theme.dim; height: parent.height } }
        }
    }
    Label {
        visible: Notifs.list.length === 0
        width: parent.width; height: 56; horizontalAlignment: Text.AlignHCenter
        text: Feed.dnd ? "Do not disturb is on" : "No notifications"; color: Theme.dim
    }
    ListView {
        id: view
        width: parent.width
        height: Math.min(contentHeight, 310)
        visible: count > 0
        clip: true; spacing: 6
        boundsBehavior: Flickable.StopAtBounds
        C.ScrollBar.vertical: C.ScrollBar { width: 6; policy: view.contentHeight > view.height ? C.ScrollBar.AsNeeded : C.ScrollBar.AlwaysOff }
        model: Notifs.list.length
        delegate: NotifItem {
            required property int index
            width: view.width
            n: Notifs.list[index] ?? Notifs.none
            onClosed: Notifs.dismiss(n)
        }
    }
    Btn {
        anchors.horizontalCenter: parent.horizontalCenter
        onClicked: Feed.panel("control-center", "notifications")
        Label { text: "Older in Noctalia"; color: Theme.secondary; font.pixelSize: 12; height: parent.height }
    }
}
