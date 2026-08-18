import QtQuick
import Quickshell.Services.Mpris

// Now-playing (MPRIS). Hidden when nothing is playing. Click toggles
// play/pause, scroll skips tracks.
BarModule {
    id: root

    readonly property var player: Mpris.players.values.length > 0 ? Mpris.players.values[0] : null
    readonly property bool playing: player !== null
        && player.playbackState === MprisPlaybackState.Playing

    visible: player !== null && player.playbackState !== MprisPlaybackState.Stopped

    icon: playing ? "󰐊" : "󰏤"
    iconColor: Theme.magenta
    label: {
        if (!player)
            return ""
        const artist = player.trackArtists && player.trackArtists.length > 0
            ? player.trackArtists.join(", ") : ""
        const t = artist !== "" ? artist + " — " + player.trackTitle : (player.trackTitle ?? "")
        return t.length > 40 ? t.slice(0, 38) + "…" : t
    }

    onClicked: {
        if (player && player.canTogglePlaying)
            player.togglePlaying()
    }
    onScrolled: dir => {
        if (!player)
            return
        if (dir > 0 && player.canGoPrevious)
            player.previous()
        else if (dir < 0 && player.canGoNext)
            player.next()
    }
}
