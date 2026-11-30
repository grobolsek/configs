import QtQuick
import Quickshell.Widgets
import qs.services
import qs.widgets

Row {
    id: root
    spacing: 14
    ClippingRectangle {
        width: 92; height: 92; radius: 14; color: Theme.containerHigh
        Icon { anchors.centerIn: parent; name: "music"; font.pixelSize: 34; color: Theme.dim }
        Image { anchors.fill: parent; source: Media.art; sourceSize: Qt.size(200, 200); fillMode: Image.PreserveAspectCrop; asynchronous: true }
    }
    Column {
        width: 220
        spacing: 3
        Label { width: parent.width; text: Media.title || "Nothing playing"; font.bold: true }
        Label { width: parent.width; text: Media.artist; color: Theme.dim; font.pixelSize: 13 }
        ValueSlider {
            width: parent.width
            visible: (Media.player?.length ?? 0) > 0
            value: Media.player ? Media.player.position / Math.max(1, Media.player.length) : 0
            onMoved: if (Media.player?.canSeek) Media.player.position = value * Media.player.length
        }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 6
            Btn { onClicked: Media.player?.previous(); Icon { name: "prev"; height: parent.height } }
            Btn { onClicked: Media.player?.togglePlaying(); Icon { name: Media.playing ? "pause" : "play"; color: Theme.primary; height: parent.height; font.pixelSize: 20 } }
            Btn { onClicked: Media.player?.next(); Icon { name: "next"; height: parent.height } }
        }
    }
    Timer { running: Media.playing; interval: 1000; repeat: true; onTriggered: Media.player?.positionChanged() }
}
