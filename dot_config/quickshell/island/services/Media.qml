pragma Singleton
import QtQuick
import QtQml
import Quickshell
import Quickshell.Services.Mpris

// Every MPRIS source (Spotify, browser, ...). The current one is whichever started
// playing last, or the one picked in the card.
Singleton {
    id: root
    readonly property var players: Mpris.players.values.filter(p => !p.dbusName.includes("playerctld") && (p.trackTitle || p.isPlaying))
    property var picked: null
    readonly property var player: players.includes(picked) ? picked : players.find(p => p.isPlaying) ?? players[0] ?? null
    readonly property var others: players.filter(p => p !== player)
    readonly property bool playing: player?.isPlaying ?? false
    readonly property string title: player?.trackTitle ?? ""
    readonly property string artist: player?.trackArtist ?? ""
    readonly property string art: player?.trackArtUrl ?? ""

    Instantiator {
        model: Mpris.players
        delegate: Connections {
            required property var modelData
            target: modelData
            function onIsPlayingChanged() { if (modelData.isPlaying) root.picked = modelData; }
            function onPostTrackChanged() {
                if (modelData.isPlaying && modelData.trackTitle)
                    Flash.show("music", modelData.trackTitle + (modelData.trackArtist ? " · " + modelData.trackArtist : ""), -1);
            }
        }
    }
}
