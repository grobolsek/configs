import QtQuick
import Quickshell.Widgets
import qs.services

// One notification (used by the card and the popup)
Rectangle {
    id: item
    property var n: ({ app: "", summary: "", body: "", actions: [], icon: "", desktop: "", urgent: false, time: 0 })
    signal closed()
    readonly property var buttons: n.actions.filter(a => a.key !== "default" && a.label).slice(0, 3)
    height: col.implicitHeight + 18; radius: 14
    color: ma.containsMouse ? Theme.containerHigh : Theme.container
    Behavior on color { ColorAnimation { duration: 120 } }

    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: item.n.actions.some(a => a.key === "default") ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: e => e.button === Qt.RightButton ? item.closed() : Notifs.open(item.n)
    }
    ClippingRectangle {
        x: 10; y: 10; width: 30; height: 30; radius: 8; color: "transparent"
        Icon { anchors.centerIn: parent; name: "bell"; font.pixelSize: 20; visible: img.status !== Image.Ready; color: item.n.urgent ? Theme.error : Theme.dim }
        IconImage { id: img; anchors.fill: parent; source: Notifs.iconSource(item.n); asynchronous: true }
    }
    Column {
        id: col
        x: 50; y: 9; width: parent.width - 60
        spacing: 2
        Label { width: parent.width - 26; text: item.n.app + "  ·  " + Notifs.ago(item.n.time); color: item.n.urgent ? Theme.error : Theme.dim; font.pixelSize: 11 }
        Label { width: parent.width; visible: text !== ""; text: item.n.summary; font.pixelSize: 13; font.bold: true; textFormat: Text.PlainText }
        Label { width: parent.width; visible: text !== ""; text: item.n.body; color: Theme.dim; font.pixelSize: 12; wrapMode: Text.Wrap; maximumLineCount: 3; textFormat: Text.PlainText }
        Row {
            visible: item.buttons.length > 0
            spacing: 6; topPadding: 4
            Repeater {
                model: item.buttons
                Chip {
                    required property var modelData
                    text: modelData.label
                    width: Math.min(110, implicitWidth)
                    onClicked: Notifs.invoke(item.n, modelData.key)
                }
            }
        }
    }
    Btn {
        anchors { right: parent.right; top: parent.top; rightMargin: 4; topMargin: 4 }
        pad: 4
        opacity: ma.containsMouse ? 1 : 0.5
        onClicked: item.closed()
        Icon { name: "x"; font.pixelSize: 13; color: Theme.dim; height: parent.height }
    }
}
