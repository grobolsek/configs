import QtQuick
import qs.services

Btn {
    id: root
    required bar
    card: "Audio"
    onRightClicked: Audio.toggleMute()
    onScrolled: d => Audio.setVolume(Audio.volume + d * 0.05)
    Icon { name: Audio.icon; height: parent.height; color: Audio.muted ? Theme.dim : Theme.secondary }
}
