import QtQuick
import QtQuick.Controls.Basic as C
import qs.services
import qs.widgets

Column {
    id: root
    width: 390
    spacing: 8
    property string filter: ""     // severity, "" = all
    property bool fixOnly: false
    readonly property var pool: Feed.audit.items.filter(i => !fixOnly || i.fixed !== "")
    readonly property var shown: pool.filter(i => filter === "" || i.sev === filter)
    readonly property var chips: [""].concat(["Critical", "High", "Medium", "Low", "Unknown"].filter(s => Feed.audit.items.some(i => i.sev === s)))

    Item {
        width: parent.width; height: 26
        Label { x: 4; height: 26; text: "Security audit"; font.bold: true }
        Row {
            anchors.right: parent.right
            Label { text: Feed.audit.checked ? "checked " + Notifs.ago(Feed.audit.checked) + (Notifs.ago(Feed.audit.checked) === "now" ? "" : " ago") : ""; color: Theme.dim; font.pixelSize: 11; height: 24 }
            Btn { onClicked: Feed.noctalia(["plugin", "cero800/arch-audit:panel", "all", "check"]); Icon { name: "refresh"; color: Theme.dim; height: parent.height } }
        }
    }
    Flow {
        width: parent.width; spacing: 4
        visible: Feed.audit.count > 0
        Chip {
            checkable: true
            checked: root.fixOnly
            text: "With fix " + Feed.audit.items.filter(i => i.fixed !== "").length
            tint: Theme.secondary
            onToggled: root.fixOnly = checked
        }
        Repeater {
            model: root.chips
            Chip {
                required property string modelData
                readonly property int n: root.pool.filter(i => modelData === "" || i.sev === modelData).length
                checked: root.filter === modelData
                text: (modelData || "All") + " " + n
                tint: modelData === "" ? Theme.fg : Feed.sevColor(modelData)
                onClicked: root.filter = modelData
            }
        }
    }
    Label {
        visible: root.shown.length === 0
        width: parent.width; height: 56; horizontalAlignment: Text.AlignHCenter
        text: Feed.audit.count === 0 ? "No known vulnerabilities" : root.fixOnly ? "No fixes available yet" : "Nothing here"; color: Theme.dim
    }
    ListView {
        id: view
        width: parent.width
        height: Math.min(contentHeight, 270)
        visible: count > 0
        clip: true; spacing: 6
        boundsBehavior: Flickable.StopAtBounds
        C.ScrollBar.vertical: C.ScrollBar { width: 6; policy: view.contentHeight > view.height ? C.ScrollBar.AsNeeded : C.ScrollBar.AlwaysOff }
        model: root.shown.length
        delegate: Rectangle {
            id: item
            required property int index
            readonly property var a: root.shown[index] ?? ({ id: "", sev: "", type: "", fixed: "", cves: [], pkgs: "" })
            width: view.width; height: col.implicitHeight + 16; radius: 14
            color: ma.containsMouse ? Theme.containerHigh : Theme.container
            Rectangle { x: 12; y: 15; width: 8; height: 8; radius: 4; color: Feed.sevColor(item.a.sev) }
            Column {
                id: col
                x: 30; y: 8; width: parent.width - 40
                spacing: 2
                Item {
                    width: parent.width; height: 20
                    Label { width: parent.width - sev.implicitWidth - 8; height: 20; text: item.a.pkgs; font.pixelSize: 13; font.bold: true }
                    Label { id: sev; anchors.right: parent.right; height: 20; text: item.a.sev; font.pixelSize: 11; color: Feed.sevColor(item.a.sev) }
                }
                Label { width: parent.width; text: item.a.type + "  ·  " + (item.a.fixed ? "fixed in " + item.a.fixed : "no fix yet"); font.pixelSize: 12; color: item.a.fixed ? Theme.secondary : Theme.dim }
                Label { width: parent.width; text: item.a.id + "  ·  " + item.a.cves.slice(0, 2).join(", ") + (item.a.cves.length > 2 ? " +" + (item.a.cves.length - 2) : ""); font.pixelSize: 11; color: Theme.dim }
            }
            MouseArea {
                id: ma
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: if (/^[A-Z][A-Z0-9]*-\d+$/.test(item.a.id)) Qt.openUrlExternally("https://security.archlinux.org/" + item.a.id)
            }
        }
    }
}
