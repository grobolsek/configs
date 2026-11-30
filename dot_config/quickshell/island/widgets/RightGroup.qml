import QtQuick
import qs.services

Row {
    id: root
    required property var bar
    spacing: 2
    Btn {
        bar: root.bar
        card: "Audit"
        onRightClicked: Feed.panel("cero800/arch-audit:panel")
        Icon { name: Feed.audit.count ? "shield" : "shield-check"; height: parent.height; color: Feed.audit.count ? Feed.sevColor(Feed.audit.worst) : Theme.fg }
        Label { visible: Feed.audit.count > 0; text: Feed.audit.count; height: parent.height }
    }
    ClaudeWidget { bar: root.bar; visible: root.bar.island }   // pills mode: in LeftGroup
    Btn {
        visible: Feed.usb > 0
        onClicked: Feed.panel("rylos/usb-manager:panel")
        Icon { name: "usb"; height: parent.height; color: Theme.primary }
        Label { visible: Feed.usb > 1; text: Feed.usb; height: parent.height }
    }
    MediaWidget { bar: root.bar }
    Btn {
        visible: Feed.layout !== ""
        onClicked: Feed.noctalia(["keyboard-layout-cycle"])
        Label { text: Feed.layout; height: parent.height }
    }
    Bell { bar: root.bar }
    Volume { bar: root.bar; visible: root.bar.island }   // pills mode: in CenterGroup
}
