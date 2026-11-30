pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Follows the Noctalia palette (read-only) from the file its luciole template generates.
Singleton {
    id: root
    property var c: ({})
    function pick(name, fallback) { return c[name] ?? fallback; }

    readonly property color primary: pick("primary", "#ffc799")
    readonly property color onPrimary: pick("on_primary", "#000000")
    readonly property color secondary: pick("secondary", "#99ffe4")
    readonly property color tertiary: pick("tertiary", "#fbadff")
    readonly property color error: pick("error", "#ff8080")
    readonly property color surface: pick("surface", "#0c0c0c")
    readonly property color container: pick("surface_container", "#1c1c1c")
    readonly property color containerHigh: pick("surface_container_highest", "#303030")
    readonly property color fg: pick("on_surface", "#ffffff")
    readonly property color dim: pick("on_surface_variant", "#a0a0a0")
    readonly property color outline: pick("outline_variant", "#505050")

    readonly property string font: "Noto Sans"
    readonly property string iconFont: icons.name
    readonly property int barHeight: 30
    readonly property int barTop: 4

    FontLoader { id: icons; source: "file:///usr/share/noctalia/assets/fonts/noctalia-tabler.ttf" }

    FileView {
        path: Quickshell.env("HOME") + "/.config/luciole/colors.toml"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            const out = {};
            for (const line of text().split("\n")) {
                const m = /^(\w+)\s*=\s*"(#[0-9a-fA-F]{6,8})"/.exec(line);
                if (m) out[m[1]] = m[2];
            }
            if (out.surface) root.c = out;
        }
    }
}
