import QtQuick
import qs.services
import qs.widgets

// Popup for new notifications. Hovering it stops the countdown.
Column {
    id: root
    width: 360
    spacing: 6
    HoverHandler { onHoveredChanged: Notifs.hold = hovered }
    Component.onDestruction: Notifs.hold = false
    Repeater {
        model: Math.min(3, Notifs.popups.length)
        NotifItem {
            required property int index
            readonly property var p: Notifs.popups[index] ?? null
            width: root.width
            n: p?.n ?? Notifs.none
            onClosed: Notifs.hide(n.id)
            Meter {
                visible: (parent.p?.total ?? 0) > 0
                anchors { bottom: parent.bottom; left: parent.left; right: parent.right; leftMargin: 16; rightMargin: 16 }
                implicitHeight: 2; height: 2
                tint: Theme.primary
                value: parent.p ? (Notifs.tick, parent.p.left / parent.p.total) : 0
            }
        }
    }
    Label {
        visible: Notifs.popups.length > 3
        width: parent.width; horizontalAlignment: Text.AlignHCenter
        text: "+" + (Notifs.popups.length - 3) + " more"; color: Theme.dim; font.pixelSize: 12
    }
}
