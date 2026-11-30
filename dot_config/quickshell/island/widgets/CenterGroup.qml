import QtQuick
import qs.services

// The workspaces sit exactly in the middle; both sides get the width of the wider one.
//   island: workspaces | restore button, fullscreen dot
//   pills:  clock | workspaces | fullscreen dot, volume
Item {
    id: root
    required property var bar
    readonly property real side: Math.max(lead.implicitWidth, extras.implicitWidth + tail.implicitWidth) + 4
    implicitWidth: ws.implicitWidth + 2 * side
    implicitHeight: 24
    width: implicitWidth; height: 24

    Row {
        id: lead
        anchors.left: parent.left
        Btn {
            visible: !root.bar.island
            bar: root.bar
            card: "Calendar"
            Label { text: Time.hm; color: Theme.secondary; height: parent.height }
        }
    }
    Workspaces { id: ws; bar: root.bar; anchors.centerIn: parent }
    Row {
        id: extras
        anchors.left: ws.right
        anchors.leftMargin: 4
        spacing: 2
        Btn {
            visible: root.bar.island
            onClicked: Feed.panel("soulmanyes/workspace-restore:panel")
            Icon { name: "layout"; height: parent.height }
        }
        FullDot { bar: root.bar }
    }
    Row {
        id: tail
        anchors.right: parent.right
        Volume { bar: root.bar; visible: !root.bar.island }
    }
}
