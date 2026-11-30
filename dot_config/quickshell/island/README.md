# Quickshell island bar

Started and stopped with `qs-bar on` / `qs-bar off` (`~/.local/bin/qs-bar`). Noctalia stays
running for the launcher, lockscreen, wallpaper and notification service.

- `settings.json`: layout (`pills` or `island`) and timings, applied on save
- `widgets/{Left,Center,Right}Group.qml`: what sits where
- `cards/`: what opens from the buttons
- `services/Feed.qml`, `services/Notifs.qml`: where the data comes from

Needs: quickshell (or noctalia-qs), Noctalia with the arch-audit, claude-sessions and
usb-manager plugins, hyprctl, busctl, lsblk, udevadm.
