import QtQuick
import Quickshell.Services.Pipewire
import qs.services as S
import qs.widgets

Column {
    id: root
    width: 300
    spacing: 8
    Row {
        spacing: 6
        Btn { onClicked: S.Audio.toggleMute(); Icon { name: S.Audio.icon; color: S.Theme.secondary; height: parent.height } }
        ValueSlider { width: 210; anchors.verticalCenter: parent.verticalCenter; value: S.Audio.volume; tint: S.Audio.muted ? S.Theme.outline : S.Theme.primary; onMoved: S.Audio.setVolume(value) }
        Label { text: Math.round(S.Audio.volume * 100) + "%"; width: 42; height: 24; horizontalAlignment: Text.AlignRight }
    }
    Row {
        visible: S.Audio.source !== null
        spacing: 6
        Btn { onClicked: S.Audio.toggleMic(); Icon { name: S.Audio.micMuted ? "mic-off" : "mic"; color: S.Audio.micMuted ? S.Theme.dim : S.Theme.secondary; height: parent.height } }
        ValueSlider { width: 210; anchors.verticalCenter: parent.verticalCenter; value: S.Audio.micVolume; tint: S.Audio.micMuted ? S.Theme.outline : S.Theme.primary; onMoved: S.Audio.setMic(value) }
        Label { text: Math.round(S.Audio.micVolume * 100) + "%"; width: 42; height: 24; horizontalAlignment: Text.AlignRight }
    }
    Repeater {
        model: S.Audio.sinks
        Rectangle {
            required property var modelData
            readonly property bool current: modelData === S.Audio.sink
            width: root.width; height: 30; radius: 15
            color: current ? S.Theme.containerHigh : ma.containsMouse ? S.Theme.container : "transparent"
            Icon { x: 10; height: 30; name: current ? "check" : "speaker"; color: current ? S.Theme.primary : S.Theme.dim }
            Label { x: 36; width: parent.width - 48; height: 30; text: S.Audio.label(parent.modelData); font.pixelSize: 13; color: parent.current ? S.Theme.fg : S.Theme.dim }
            MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Pipewire.preferredDefaultAudioSink = parent.modelData }
        }
    }
}
