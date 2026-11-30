import QtQuick
import qs.services

Row {
    id: root
    required property var bar
    spacing: 2
    Btn {
        visible: root.bar.island
        onClicked: Feed.panel("launcher")
        Icon { name: "search"; color: Theme.secondary; height: parent.height }
    }
    Btn {
        visible: root.bar.island   // pills mode: the clock is in CenterGroup
        bar: root.bar
        card: "Calendar"
        Label { text: Time.full; color: Theme.secondary; height: parent.height }
    }
    Btn {
        bar: root.bar
        card: "System"
        onRightClicked: Feed.panel("control-center", "system")
        spacing: 8
        Gauge { icon: "flame"; value: Feed.sys.cpuTemp / 100 }
        Gauge { icon: "gpu"; value: Feed.sys.gpuTemp / 100 }
        Gauge { icon: "ram"; value: Feed.sys.memUsed / Feed.sys.memTotal; text: Feed.sys.memUsed.toFixed(1) + " GiB" }
    }
    ClaudeWidget { bar: root.bar; visible: !root.bar.island }
}
