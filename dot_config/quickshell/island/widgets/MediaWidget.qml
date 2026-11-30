import QtQuick
import Quickshell.Widgets
import qs.services

Btn {
    id: root
    required bar
    visible: Media.player !== null && Media.title !== ""
    card: "MediaCard"
    onRightClicked: Media.player?.togglePlaying()
    onScrolled: d => d > 0 ? Media.player?.next() : Media.player?.previous()
    ClippingRectangle {
        id: art
        width: 22; height: 22; radius: 11
        anchors.verticalCenter: parent.verticalCenter
        color: Theme.containerHigh
        Icon { anchors.centerIn: parent; name: "music"; font.pixelSize: 13; visible: img.status !== Image.Ready }
        Image { id: img; anchors.fill: parent; source: Media.art; sourceSize: Qt.size(64, 64); fillMode: Image.PreserveAspectCrop; asynchronous: true }
        RotationAnimation on rotation { from: 0; to: 360; duration: 8000; loops: Animation.Infinite; running: root.visible && root.bar.contentShown; paused: running && !Media.playing }
    }
}
