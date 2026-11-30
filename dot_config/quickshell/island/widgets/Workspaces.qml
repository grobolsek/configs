import QtQuick
import qs.services

Item {
    id: root
    required property var bar
    readonly property var list: Feed.hypr.mons[bar.screen.name]?.ws ?? []
    implicitWidth: row.implicitWidth
    implicitHeight: 24

    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: e => Feed.dispatch('hl.dsp.focus({ workspace = "m' + (e.angleDelta.y > 0 ? "-1" : "+1") + '" })')
    }
    Row {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        Repeater {
            model: root.list.length
            Item {
                required property int index
                readonly property var ws: root.list[index] ?? ({})
                width: dot.width + 4; height: 24
                Rectangle {
                    id: dot
                    anchors.centerIn: parent
                    // active: round dot, others: narrow vertical pills
                    width: ws.active ? 10 : ma.containsMouse ? 7 : 5
                    height: 10; radius: width / 2
                    color: ws.active ? Theme.primary : ws.occupied ? Theme.dim : Theme.outline
                    Behavior on width { NumberAnimation { duration: 260; easing.type: Easing.OutBack } }
                    Behavior on color { ColorAnimation { duration: 200 } }
                }
                MouseArea {
                    id: ma
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Feed.dispatch("hl.dsp.focus({ workspace = " + (ws.id > 0 ? ws.id : JSON.stringify("name:" + ws.name)) + " })")
                }
            }
        }
    }
}
