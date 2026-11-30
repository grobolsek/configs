import QtQuick
import qs.services
import qs.widgets

Column {
    id: root
    width: 310
    spacing: 8
    Label { visible: Feed.claude.length === 0; text: "No Claude sessions"; color: Theme.dim }
    Repeater {
        model: Feed.claude.length
        Item {
            required property int index
            readonly property var s: Feed.claude[index] ?? ({ name: "", cwd: "", status: "idle", waitingFor: "" })
            readonly property color tint: s.status === "waiting" ? Theme.error : s.status === "busy" ? Theme.primary : Theme.dim
            width: root.width; height: 36
            Rectangle { x: 2; width: 8; height: 8; radius: 4; anchors.verticalCenter: parent.verticalCenter; color: parent.tint }
            Column {
                x: 20
                Label { width: 190; text: s.name; font.pixelSize: 13 }
                Label { width: 190; text: s.cwd; color: Theme.dim; font.pixelSize: 11 }
            }
            Label { anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; width: Math.min(96, implicitWidth); text: s.status === "waiting" ? (s.waitingFor || "needs input") : s.status; color: parent.tint; font.pixelSize: 12 }
        }
    }
    Repeater {
        model: Feed.limits.length
        Row {
            required property int index
            readonly property var l: Feed.limits[index] ?? ({ label: "", percent: 0 })
            spacing: 8
            Label { text: l.label; width: 70; height: 18; color: Theme.dim; font.pixelSize: 12 }
            Meter { width: 180; anchors.verticalCenter: parent.verticalCenter; value: l.percent / 100; tint: value >= 0.9 ? Theme.error : Theme.primary }
            Label { text: Math.round(l.percent) + "%"; width: 40; height: 18; horizontalAlignment: Text.AlignRight; font.pixelSize: 12 }
        }
    }
    Btn {
        anchors.horizontalCenter: parent.horizontalCenter
        onClicked: Feed.panel("lfdominguez/claude-sessions:panel")
        Label { text: "Open sessions panel"; color: Theme.secondary; font.pixelSize: 12; height: parent.height }
    }
}
