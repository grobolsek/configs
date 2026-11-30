import QtQuick
import qs.services
import qs.widgets

Column {
    id: root
    width: 280
    spacing: 10
    component Stat: Column {
        id: s
        property string icon
        property string label
        property string detail
        property real value
        width: root.width
        spacing: 5
        Item {
            width: parent.width; height: 20
            Row {
                spacing: 8
                Icon { name: s.icon; height: 20 }
                Label { text: s.label; height: 20 }
            }
            Label { anchors.right: parent.right; text: s.detail; height: 20; color: Theme.dim; font.pixelSize: 13 }
        }
        Meter { width: parent.width; value: s.value }
    }
    Stat { icon: "cpu"; label: "CPU"; value: Feed.sys.cpu / 100; detail: Feed.sys.cpu + "%  ·  " + Feed.sys.cpuTemp + " °C" }
    Stat { icon: "gpu"; label: "GPU"; value: Feed.sys.gpu / 100; detail: Feed.sys.gpu + "%  ·  " + Feed.sys.gpuTemp + " °C" }
    Stat { icon: "ram"; label: "RAM"; value: Feed.sys.memUsed / Feed.sys.memTotal; detail: Feed.sys.memUsed.toFixed(1) + " / " + Feed.sys.memTotal.toFixed(1) + " GiB" }
}
