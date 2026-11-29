#!/usr/bin/env python3
"""Show/hide Noctalia's full bar ("full") over the island bar ("default").

  bar-expand.py daemon   keep running (started from Hyprland autostart):
                         - hover the island ~0.4 s  -> show the full bar
                         - full bar hides 10 s after the pointer leaves it
  bar-expand.py toggle   show / hide now (Super+B, click on the island)
"""
import json, os, subprocess, sys, time

HIDE_AFTER = 10.0     # seconds without the pointer on the bar
HOVER_DWELL = 0.4     # seconds on the island before the full bar opens
POLL = 0.2
BAR_TOP = 4           # margin_edge
BAR_H = 30            # thickness
FULL_INSET = 240      # bar.full margin_ends
ISLAND_HALF = 90      # half width of the island hover zone
STATE = os.path.join(os.environ.get("XDG_RUNTIME_DIR", "/tmp"), "noctalia-bar-expand")


def sh(*args):
    return subprocess.run(args, capture_output=True, text=True).stdout


def msg(*args):
    subprocess.run(["noctalia", "msg", *args], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def deadline():
    try:
        return float(open(STATE).read())
    except (OSError, ValueError):
        return None


def show():
    msg("bar-show", "full")
    open(STATE, "w").write(str(time.time() + HIDE_AFTER))


def hide():
    msg("bar-hide", "full")
    try:
        os.remove(STATE)
    except OSError:
        pass


def toggle():
    hide() if deadline() is not None else show()


def monitors():
    return json.loads(sh("hyprctl", "-j", "monitors") or "[]")


def where(mons):
    """Return ('island'|'bar'|None) for the pointer position."""
    try:
        c = json.loads(sh("hyprctl", "-j", "cursorpos"))
    except ValueError:
        return None
    x, y = c["x"], c["y"]
    for m in mons:
        w, h = (m["height"], m["width"]) if m.get("transform", 0) % 2 else (m["width"], m["height"])
        w, h = w / m["scale"], h / m["scale"]
        if not (m["x"] <= x < m["x"] + w and m["y"] <= y < m["y"] + h):
            continue
        ly, lx = y - m["y"], x - m["x"]
        if ly > BAR_TOP + BAR_H + 2:
            return None
        if abs(lx - w / 2) <= ISLAND_HALF:
            return "island"
        if FULL_INSET <= lx <= w - FULL_INSET:
            return "bar"
    return None


def panel_open():
    """True while a Noctalia panel (attached to the bar or floating) is open."""
    try:
        layers = json.loads(sh("hyprctl", "-j", "layers") or "{}")
    except ValueError:
        return False
    return any("panel" in s.get("namespace", "")
               for mon in layers.values() for lvl in mon.get("levels", {}).values() for s in lvl)


def daemon():
    hide()
    mons, mons_at, dwell = monitors(), time.time(), 0.0
    while True:
        time.sleep(POLL)
        now = time.time()
        if now - mons_at > 15:
            mons, mons_at = monitors(), now
        spot = where(mons)
        dl = deadline()
        if dl is None:  # collapsed
            dwell = dwell + POLL if spot == "island" else 0.0
            if dwell >= HOVER_DWELL:
                show()
                dwell = 0.0
        elif spot is not None or panel_open():  # expanded and in use: extend
            open(STATE, "w").write(str(now + HIDE_AFTER))
        elif now >= dl:
            hide()


if __name__ == "__main__":
    {"daemon": daemon, "toggle": toggle, "show": show, "hide": hide}[sys.argv[1] if len(sys.argv) > 1 else "toggle"]()
