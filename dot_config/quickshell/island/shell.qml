//@ pragma UseQApplication
//@ pragma Env QS_NO_RELOAD_POPUP=1
import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

ShellRoot {
    id: shell

    Variants {
        id: bars
        model: Quickshell.screens
        Bar {}
    }

    // qs -c island ipc call bar <function>   (the qs-bar script wraps these)
    IpcHandler {
        target: "bar"

        function toggle(): void {
            for (const b of bars.instances)
                if (b.screen.name === Feed.hypr.focused) b.toggle();
        }
        function mode(m: string): string {
            if (m === "toggle") m = Settings.mode === "island" ? "pills" : "island";
            if (m !== "island" && m !== "pills") return "mode must be island, pills or toggle";
            Settings.setMode(m);
            return m;
        }
        function card(name: string): void {
            for (const b of bars.instances)
                if (b.screen.name === Feed.hypr.focused) b.openCardByName(name);
        }
        function expand(): void {
            for (const b of bars.instances) b.expanded = true;
        }
        function collapse(): void {
            for (const b of bars.instances) { b.closeCard(); b.expanded = false; }
        }
        function flash(icon: string, text: string): void { Flash.show(icon, text, -1); }
    }

    Component.onCompleted: {
        Audio.sinkReady; Media.player; Notifs.unread; // start the singletons that raise flashes
    }
}
