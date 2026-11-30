pragma Singleton
import Quickshell

// Tabler codepoints (same font Noctalia uses)
Singleton {
    readonly property var map: ({
        "search": "", "flame": "", "gpu": "", "ram": "", "cpu": "",
        "layout": "", "shield": "阮", "shield-check": "", "brain": "",
        "bell": "", "bell-off": "", "bell-ringing": "", "keyboard": "",
        "volume": "", "volume-low": "", "volume-mute": "", "usb": "",
        "play": "", "pause": "", "prev": "", "next": "",
        "headphones": "", "speaker": "", "mic": "", "mic-off": "", "music": "",
        "x": "\uEB55", "trash": "\uEB41", "refresh": "\uEB13",
        "left": "", "right": "", "check": ""
    })
    function get(n) { return map[n] ?? ""; }
}
