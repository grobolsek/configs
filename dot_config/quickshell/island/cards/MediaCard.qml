import QtQuick
import Quickshell.Widgets
import qs.services
import qs.widgets

Column {
    id: root
    width: 326
    spacing: 10

    component Art: ClippingRectangle {
        id: art
        property string source: ""
        color: Theme.containerHigh
        Icon { anchors.centerIn: parent; name: "music"; font.pixelSize: art.width * 0.4; color: Theme.dim }
        Image { anchors.fill: parent; source: art.source; sourceSize: Qt.size(200, 200); fillMode: Image.PreserveAspectCrop; asynchronous: true }
    }

    Row {
        spacing: 14
        Art { width: 92; height: 92; radius: 14; source: Media.art }
        Column {
            width: 220
            spacing: 2
            Label { width: parent.width; text: Media.player?.identity ?? ""; color: Theme.secondary; font.pixelSize: 11; visible: Media.players.length > 1 }
            Label { width: parent.width; text: Media.title || "Nothing playing"; font.bold: true; textFormat: Text.PlainText }
            Label { width: parent.width; text: Media.artist; color: Theme.dim; font.pixelSize: 13; visible: text !== ""; textFormat: Text.PlainText }
            ValueSlider {
                width: parent.width
                visible: (Media.player?.lengthSupported ?? false) && Media.player.length > 0
                value: Media.player ? Media.player.position / Math.max(1, Media.player.length) : 0
                enabled: Media.player?.canSeek ?? false
                wheelEnabled: false
                onMoved: Media.player.position = value * Media.player.length
            }
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 6
                Btn { enabled: Media.player?.canGoPrevious ?? false; opacity: enabled ? 1 : 0.35; onClicked: Media.player.previous(); Icon { name: "prev"; height: parent.height } }
                Btn { onClicked: Media.player?.togglePlaying(); Icon { name: Media.playing ? "pause" : "play"; color: Theme.primary; height: parent.height; font.pixelSize: 20 } }
                Btn { enabled: Media.player?.canGoNext ?? false; opacity: enabled ? 1 : 0.35; onClicked: Media.player.next(); Icon { name: "next"; height: parent.height } }
            }
        }
    }

    // the other sources: play/pause directly, click to make one the main source
    Repeater {
        model: Media.others
        Rectangle {
            id: other
            required property var modelData
            width: root.width; height: 46; radius: 14
            color: ma.containsMouse ? Theme.containerHigh : Theme.container
            MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Media.picked = other.modelData }
            Art { x: 7; y: 7; width: 32; height: 32; radius: 8; source: other.modelData.trackArtUrl }
            Column {
                x: 48; width: parent.width - 92
                anchors.verticalCenter: parent.verticalCenter
                Label { width: parent.width; text: other.modelData.trackTitle || other.modelData.identity; font.pixelSize: 13; textFormat: Text.PlainText }
                Label { width: parent.width; text: other.modelData.identity + (other.modelData.trackArtist ? "  ·  " + other.modelData.trackArtist : ""); color: Theme.dim; font.pixelSize: 11; textFormat: Text.PlainText }
            }
            Btn {
                anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                onClicked: other.modelData.togglePlaying()
                Icon { name: other.modelData.isPlaying ? "pause" : "play"; color: other.modelData.isPlaying ? Theme.primary : Theme.fg; height: parent.height }
            }
        }
    }
    Timer { running: Media.playing; interval: 1000; repeat: true; onTriggered: Media.player?.positionChanged() }
}
