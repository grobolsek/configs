import QtQuick
import qs.services

Btn {
    id: root
    required bar
    card: "Claude"
    readonly property bool waiting: Feed.claude.some(s => s.status === "waiting")
    readonly property bool busy: Feed.claude.some(s => s.status === "busy")
    readonly property var five: Feed.limits.find(l => l.label === "5h") ?? null
    onRightClicked: Feed.panel("lfdominguez/claude-sessions:panel")
    Icon { name: root.waiting ? "bell-ringing" : "brain"; height: parent.height; color: root.waiting ? Theme.error : root.busy ? Theme.primary : Theme.dim }
    Repeater {
        model: Math.min(8, Feed.claude.length)
        Rectangle {
            required property int index
            readonly property string status: Feed.claude[index]?.status ?? "idle"
            width: 7; height: 7; radius: 4
            anchors.verticalCenter: parent.verticalCenter
            color: status === "waiting" ? Theme.error : status === "busy" ? Theme.primary : Theme.outline
        }
    }
    Meter {
        visible: root.five !== null
        width: 28; height: 4; implicitHeight: 4
        anchors.verticalCenter: parent.verticalCenter
        value: (root.five?.percent ?? 0) / 100
        tint: value >= 0.9 ? Theme.error : Theme.primary
    }
    Label {
        visible: root.five !== null
        text: Math.round(root.five?.percent ?? 0) + "%"
        font.pixelSize: 11; font.bold: true; height: parent.height
        color: (root.five?.percent ?? 0) >= 90 ? Theme.error : Theme.primary
    }
}
