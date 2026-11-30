pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Notification history. Noctalia stays the notification server; this listens on the
// session bus and sends actions/closes back through it. Kept in memory only.
Singleton {
    id: root
    readonly property int max: 50
    property var list: []                // newest first
    onListChanged: store.json = JSON.stringify(list)
    property alias unread: store.unread

    PersistentProperties {  // survives config reloads, not restarts
        id: store
        reloadableId: "island-notifs"
        property string json: "[]"   // plain string: JS objects cannot cross a reload
        property int unread: 0
        onLoaded: root.list = Feed.parse(json) ?? []
    }

    readonly property var none: ({ id: 0, app: "", summary: "", body: "", actions: [], icon: "", desktop: "", urgent: false, time: 0 })

    // ── popups ──────────────────────────────────────────────────────────────
    property var popups: []          // [{ n, left, total, screen }], newest first; total 0 = stays
    property bool hold: false
    property int tick: 0
    function popup(n, timeout) {
        if (Feed.dnd) return;
        const total = timeout === 0 || (n.urgent && timeout < 0) ? 0 : timeout > 0 ? Math.max(3000, timeout) : 6000;
        popups = [{ n: n, left: total, total: total, screen: Feed.hypr.focused }].concat(popups.filter(p => p.n.id !== n.id)).slice(0, 10);
    }
    function hide(id) { popups = popups.filter(p => p.n.id !== id); }
    Timer {
        running: root.popups.some(p => p.total > 0) && !root.hold
        repeat: true; interval: 100
        onTriggered: {
            for (const p of root.popups) if (p.total > 0) p.left -= interval;
            if (root.popups.some(p => p.total > 0 && p.left <= 0)) root.popups = root.popups.filter(p => p.total === 0 || p.left > 0);
            root.tick++;
        }
    }
    function add(n, timeout, quiet) {
        seen[n.id] = true;
        list = [n].concat(list.filter(o => o.id !== n.id)).slice(0, max); // same id = update
        if (quiet) return;
        store.unread++;
        popup(n, timeout);
    }

    // Noctalia's own messages (plugins etc.) never reach the bus; pick them up here
    property var seen: ({})
    property bool seeded: false
    function merge(active) {
        for (const x of active.slice().reverse()) {
            const v = k => x[k]?.data, id = v("id");
            if (!id || seen[id] || v("app_name") !== "Noctalia") continue;
            const acts = [], raw = v("actions") ?? [];
            for (let i = 0; i + 1 < raw.length; i += 2) acts.push({ key: raw[i], label: raw[i + 1] });
            add({ id: id, app: "Noctalia", summary: plain(v("summary")), body: plain(v("body")), actions: acts,
                  icon: String(v("icon") ?? ""), desktop: "", urgent: v("urgency") === 2, time: Date.now() }, v("timeout") ?? -1, !seeded);
        }
        seeded = true;
    }

    property var pending: ({})   // calls waiting for the id Noctalia gives them

    function handle(m) {
        const p = m.payload?.data;
        if (!p) return;
        if (m.type === "method_call" && m.member === "Notify") {
            const hints = p[6] ?? {}, acts = [];
            for (let i = 0; i + 1 < p[5].length; i += 2) acts.push({ key: p[5][i], label: p[5][i + 1] });
            const n = {
                id: 0, app: p[0] || "Notification", summary: plain(p[3]), body: plain(p[4]), actions: acts,
                icon: String(hints["image-path"]?.data ?? hints["image_path"]?.data ?? p[2] ?? ""),
                desktop: String(hints["desktop-entry"]?.data ?? ""),
                urgent: hints.urgency?.data === 2, time: Date.now(), timeout: p[7] ?? -1
            };
            const waiting = Object.assign({}, pending);
            waiting[m.sender + "/" + m.cookie] = n;
            pending = waiting;
        } else if (m.type === "method_return" && m.payload.type === "u") {
            const key = m.destination + "/" + m.reply_cookie, n = pending[key];
            if (!n) return;
            const waiting = Object.assign({}, pending);
            delete waiting[key];
            pending = waiting;
            n.id = p[0];
            add(n, n.timeout, false);
        }
    }
    function plain(s) {
        return String(s ?? "").replace(/<[^>]*>/g, "").replace(/&lt;/g, "<").replace(/&gt;/g, ">").replace(/&quot;/g, '"').replace(/&#39;|&apos;/g, "'").replace(/&amp;/g, "&").trim();
    }
    function call(args) {
        Quickshell.execDetached(["busctl", "--user", "call", "org.freedesktop.Notifications", "/org/freedesktop/Notifications", "org.freedesktop.Notifications"].concat(args));
    }
    function invoke(n, key) { call(["InvokeAction", "us", String(n.id), key]); dismiss(n); }
    function open(n) { if (n.actions.some(a => a.key === "default")) invoke(n, "default"); }
    function dismiss(n) { hide(n.id); call(["CloseNotification", "u", String(n.id)]); list = list.filter(o => o.id !== n.id); }
    function clear() { Feed.noctalia(["notification-clear-active"]); list = []; popups = []; store.unread = 0; }
    function ago(t) {
        const m = Math.floor((Time.now.getTime() - t) / 60000);
        return m < 1 ? "now" : m < 60 ? m + " min" : m < 1440 ? Math.floor(m / 60) + " h" : Math.floor(m / 1440) + " d";
    }
    function iconSource(n) {
        for (const i of [n.icon, n.desktop, n.app.toLowerCase()]) {
            if (!i) continue;
            if (i.startsWith("file://")) return i;
            if (i.startsWith("/")) return "file://" + i;
            const s = Quickshell.iconPath(i, true);
            if (s) return s;
        }
        return "";
    }

    Process {
        id: monitor
        running: true
        command: ["busctl", "--user", "monitor", "--json=short",
                  "--match=type='method_call',interface='org.freedesktop.Notifications',member='Notify'",
                  "--match=type='method_return',sender='org.freedesktop.Notifications'"]
        stdout: SplitParser { onRead: l => { const m = Feed.parse(l); if (m) root.handle(m); } }
        onExited: restart.start()
    }
    Timer { id: restart; interval: 5000; onTriggered: monitor.running = true }
}
