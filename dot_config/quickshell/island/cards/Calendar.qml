import QtQuick
import QtQuick.Controls.Basic as C
import qs.services
import qs.widgets

Column {
    id: root
    property int offset: 0
    readonly property date first: new Date(Time.now.getFullYear(), Time.now.getMonth() + offset, 1)
    spacing: 6
    width: 266

    Item {
        width: parent.width; height: 26
        Label { height: 26; x: 6; text: Time.loc.toString(root.first, "MMMM yyyy"); font.bold: true }
        Row {
            anchors.right: parent.right
            Btn { onClicked: root.offset--; Icon { name: "left"; height: parent.height } }
            Btn { visible: root.offset !== 0; onClicked: root.offset = 0; Rectangle { width: 7; height: 7; radius: 4; color: Theme.primary; anchors.verticalCenter: parent.verticalCenter } }
            Btn { onClicked: root.offset++; Icon { name: "right"; height: parent.height } }
        }
    }
    C.DayOfWeekRow {
        width: parent.width; height: 24; padding: 0; spacing: 0
        locale: Time.loc
        delegate: Label {
            required property var model
            text: model.shortName.slice(0, 3)
            color: Theme.dim; font.pixelSize: 12; horizontalAlignment: Text.AlignHCenter
        }
    }
    C.MonthGrid {
        width: parent.width; height: 168; padding: 0; spacing: 0
        locale: Time.loc
        month: root.first.getMonth()
        year: root.first.getFullYear()
        delegate: Item {
            required property var model
            Rectangle { anchors.centerIn: parent; width: 28; height: 28; radius: 14; color: Theme.primary; visible: model.today }
            Label {
                anchors.centerIn: parent
                text: model.day; font.pixelSize: 13; font.bold: model.today
                color: model.today ? Theme.onPrimary : model.month === root.first.getMonth() ? Theme.fg : Theme.outline
            }
        }
    }
}
