pragma Singleton
import QtQuick
import QtQml
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

// All widget data, from Quickshell's own modules plus standard tools
// (hyprctl, lsblk, udevadm, busctl, noctalia).
Singleton {
    id: root
    readonly property string home: Quickshell.env("HOME")
    readonly property string plugins: home + "/.local/state/noctalia/plugins"

    property string layout: ""
    property var sys: ({ cpuTemp: 0, gpuTemp: 0, cpu: 0, gpu: 0, memUsed: 0, memTotal: 1 })
    property var claude: []
    property var limits: []
    property var audit: ({ count: 0, worst: "", items: [], checked: 0 })
    property int usb: 0
    property bool dnd: false

    function noctalia(args) { Quickshell.execDetached(["noctalia", "msg"].concat(args)); }
    function panel(id, ctx) { noctalia(["panel-toggle", id].concat(ctx ? [ctx] : [])); }
    function dispatch(lua) { Hyprland.dispatch(lua); }
    // Super+B drives this bar while it runs (runtime bind only, config files stay untouched)
    function rebind() { Quickshell.execDetached([home + "/.local/bin/qs-bar", "_bind"]); }
    function sevColor(s) { return ["Critical", "High"].includes(s) ? Theme.error : s === "Medium" ? Theme.tertiary : s === "Low" ? Theme.primary : Theme.dim; }
    function parse(s) { try { return JSON.parse(s); } catch (e) { return null; } }

    Component.onCompleted: { rebind(); refreshHypr(); }

    // ── Hyprland: workspaces, fullscreen dot, keyboard layout ───────────────
    readonly property var hypr: {
        const mons = {}, spaces = Hyprland.workspaces.values;
        for (const m of Hyprland.monitors.values) {
            const active = m.activeWorkspace?.name ?? "";
            const special = m.lastIpcObject?.specialWorkspace?.name ?? "";
            const mine = spaces.filter(w => w.monitor?.name === m.name && !w.name.startsWith("special"));
            mine.sort((a, b) => (a.id <= 0) - (b.id <= 0) || a.id - b.id);
            mons[m.name] = {
                // a maximized/fullscreen window is visible on this monitor
                full: spaces.some(w => w.hasFullscreen && w.name !== "" && (w.name === active || w.name === special)),
                ws: mine.map(w => ({ id: w.id, name: w.name, active: w.name === active, occupied: (w.toplevels?.values.length ?? 0) > 0 }))
            };
        }
        return { focused: Hyprland.focusedMonitor?.name ?? "", mons: mons };
    }
    function refreshHypr() { Hyprland.refreshWorkspaces(); Hyprland.refreshMonitors(); Hyprland.refreshToplevels(); }
    Connections {
        target: Hyprland
        function onRawEvent(e) {
            if (e.name === "activelayout") layoutProc.running = true;
            else if (e.name === "configreloaded") root.rebind();
            // Quickshell does not track fullscreen/special state by itself
            else if (["fullscreen", "activespecial", "openwindow", "closewindow", "movewindow", "monitoradded"].includes(e.name)) hyprTimer.restart();
        }
    }
    Timer { id: hyprTimer; interval: 30; onTriggered: root.refreshHypr() }
    Process {
        id: layoutProc
        running: true
        command: ["hyprctl", "-j", "devices"]
        stdout: StdioCollector {
            onStreamFinished: {
                const kbs = root.parse(text)?.keyboards ?? [];
                const kb = kbs.find(k => k.main) ?? kbs[0];
                const codes = (kb?.layout ?? "").split(",");
                const now = (codes[kb?.active_layout_index ?? 0] ?? codes[0]).toUpperCase();
                if (root.layout && root.layout !== now) Flash.show("keyboard", now, -1);
                root.layout = now;
            }
        }
    }

    // ── System stats ────────────────────────────────────────────────────────
    property var prevCpu: [0, 0]
    function sysSet(o) { sys = Object.assign({}, sys, o); }
    Process {  // hwmon numbers change between boots, so look the sensors up once
        running: true
        command: ["sh", "-c", "for d in /sys/class/hwmon/*; do echo \"$(cat $d/name) $d/temp1_input\"; done; for f in /sys/class/drm/card*/device/gpu_busy_percent; do echo \"busy $f\"; done"]
        stdout: SplitParser {
            onRead: l => {
                const [name, path] = l.split(" ");
                if (name === "k10temp" || name === "coretemp") cpuTemp.path = path;
                else if (name === "amdgpu") gpuTemp.path = path;
                else if (name === "busy") gpuBusy.path = path;
            }
        }
    }
    FileView { id: cpuTemp; printErrors: false; onLoaded: root.sysSet({ cpuTemp: Math.round(Number(text()) / 1000) }) }
    FileView { id: gpuTemp; printErrors: false; onLoaded: root.sysSet({ gpuTemp: Math.round(Number(text()) / 1000) }) }
    FileView { id: gpuBusy; printErrors: false; onLoaded: root.sysSet({ gpu: Number(text()) }) }
    FileView {
        id: stat
        path: "/proc/stat"
        onLoaded: {
            const f = text().split("\n")[0].trim().split(/\s+/).slice(1, 9).map(Number);
            const total = f.reduce((a, b) => a + b, 0), idle = f[3] + f[4];
            const dt = total - root.prevCpu[0], di = idle - root.prevCpu[1];
            root.prevCpu = [total, idle];
            if (dt > 0) root.sysSet({ cpu: Math.round(100 * (1 - di / dt)) });
        }
    }
    FileView {
        id: meminfo
        path: "/proc/meminfo"
        onLoaded: {
            const kb = k => Number(new RegExp(k + ":\\s+(\\d+)").exec(text())?.[1] ?? 0);
            root.sysSet({ memUsed: (kb("MemTotal") - kb("MemAvailable")) / 1048576, memTotal: kb("MemTotal") / 1048576 });
        }
    }
    Timer {
        running: true; repeat: true; interval: 2000
        onTriggered: { for (const f of [stat, meminfo, cpuTemp, gpuTemp, gpuBusy]) if (f.path) f.reload(); }
    }

    // ── Claude sessions + plan limit (claude-sessions plugin script) ────────
    function rebuildClaude() {
        const rank = { waiting: 0, busy: 1, idle: 2 }, out = [];
        for (let i = 0; i < sessions.count; i++) {
            const s = sessions.objectAt(i), d = s?.info;
            if (!d || !s.alive) continue;  // files of crashed sessions linger
            out.push({ name: d.name || (d.cwd ?? "").split("/").pop(), cwd: (d.cwd ?? "").replace(root.home, "~"),
                       status: d.status || "idle", waitingFor: d.waitingFor || "" });
        }
        out.sort((a, b) => (rank[a.status] ?? 3) - (rank[b.status] ?? 3) || a.name.localeCompare(b.name));
        if (JSON.stringify(out) !== JSON.stringify(claude)) claude = out;
    }
    FolderListModel { id: sessionFiles; folder: "file://" + root.home + "/.claude/sessions"; nameFilters: ["*.json"]; showDirs: false }
    Instantiator {
        id: sessions
        model: sessionFiles
        onObjectRemoved: Qt.callLater(root.rebuildClaude)
        delegate: QtObject {
            id: ses
            required property string filePath
            property var info: null
            property bool alive: false
            property FileView file: FileView {
                path: ses.filePath
                printErrors: false
                onLoaded: { const d = root.parse(text()); if (d) ses.info = d; root.rebuildClaude(); }
            }
            property FileView proc: FileView {
                path: ses.info ? "/proc/" + ses.info.pid + "/comm" : ""
                printErrors: false
                onLoaded: { ses.alive = true; root.rebuildClaude(); }
                onLoadFailed: { ses.alive = false; root.rebuildClaude(); }
            }
            property Timer poll: Timer { running: true; repeat: true; interval: 2000; onTriggered: { ses.file.reload(); if (ses.info) ses.proc.reload(); } }
        }
    }
    Process {
        id: limitsProc
        command: [root.plugins + "/materialized/community/claude-sessions/limits.sh", root.home + "/.claude", "fetch"]
        stdout: StdioCollector { onStreamFinished: { const l = root.parse(text); if (l) root.limits = l.filter(x => x.percent !== null && x.percent !== undefined); } }
    }
    Timer { running: true; repeat: true; triggeredOnStart: true; interval: 300000; onTriggered: limitsProc.running = true }

    // ── Arch audit (snapshot written by the Noctalia plugin) ────────────────
    FileView {
        path: root.plugins + "/data/cero800/arch-audit/snapshot.json"
        printErrors: false
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            const d = root.parse(text());
            if (!d?.raw) return;
            const order = ["Critical", "High", "Medium", "Low", "Unknown"];
            const items = d.raw.map(r => ({
                id: r.name, sev: order.includes(r.severity) ? r.severity : "Unknown", type: r.type ?? "unknown",
                fixed: r.fixed || "", cves: r.issues ?? [],
                pkgs: (r.packages ?? []).map(n => n + (d.installed?.[n] ? " " + d.installed[n] : "")).join(", ")
            }));
            items.sort((a, b) => order.indexOf(a.sev) - order.indexOf(b.sev) || a.pkgs.localeCompare(b.pkgs));
            root.audit = { count: items.length, worst: items[0]?.sev ?? "", items: items, checked: d.checkedAtMs ?? 0 };
        }
    }

    // ── USB / SD drives ─────────────────────────────────────────────────────
    Process {
        id: lsblk
        running: true
        command: ["lsblk", "-Jdbo", "NAME,TRAN,SIZE"]
        stdout: StdioCollector {
            onStreamFinished: root.usb = (root.parse(text)?.blockdevices ?? []).filter(d => Number(d.size) > 0 && (d.tran === "usb" || d.name.startsWith("mmcblk"))).length
        }
    }
    Process {
        running: true
        command: ["udevadm", "monitor", "--udev", "--subsystem-match=block"]
        stdout: SplitParser { onRead: usbTimer.restart() }
    }
    Timer { id: usbTimer; interval: 500; onTriggered: lsblk.running = true }

    // ── Noctalia state ──────────────────────────────────────────────────────
    Process {
        id: noct
        command: ["sh", "-c", "noctalia msg status; noctalia msg notification-dnd-status; busctl --user --json=short call org.freedesktop.Notifications /org/freedesktop/Notifications org.freedesktop.Notifications GetNotifications"]
        stdout: StdioCollector {
            onStreamFinished: {
                const end = text.indexOf("\n}") + 2, s = root.parse(text.slice(0, end));
                if (!s) return;
                const rest = text.slice(end).trim().split("\n");
                root.dnd = rest[0] === "on";
                const active = root.parse(rest[1])?.data?.[0];
                if (active) Notifs.merge(active);
                if ((s.activePanelId ?? "").startsWith("control-center")) Notifs.unread = 0;
                // Noctalia shows its bars again after a config reload
                if (s.barVisible) root.noctalia(["bar-hide"]);
            }
        }
    }
    Timer { running: true; repeat: true; triggeredOnStart: true; interval: 2000; onTriggered: noct.running = true }
}
