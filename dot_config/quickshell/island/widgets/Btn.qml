import QtQuick
import QtQuick.Controls.Basic as C
import qs.services

// A bar button (Qt Quick Controls AbstractButton). With `card` set it opens that
// card on hover; leave `card` empty for plain click buttons.
C.AbstractButton {
    id: root
    default property alias items: row.data
    property var bar: null
    property string card: ""
    property real pad: 6
    property bool on: card !== "" && bar?.card === card
    signal rightClicked()
    signal scrolled(int dir)

    padding: 0
    horizontalPadding: pad
    spacing: 5
    implicitHeight: 24
    focusPolicy: Qt.NoFocus

    background: Rectangle {
        radius: height / 2
        color: Theme.fg
        opacity: root.on ? 0.14 : root.pressed ? 0.18 : root.hovered ? 0.10 : 0
        Behavior on opacity { NumberAnimation { duration: 120 } }
    }
    contentItem: Row { id: row; spacing: root.spacing }

    onClicked: if (card) bar.openCard(card, root)
    onHoveredChanged: if (hovered && card && bar.hoverOpens) dwell.restart(); else dwell.stop()
    // short dwell, so passing over other buttons on the way to a card does not switch cards
    Timer { id: dwell; interval: Settings.hoverOpen; onTriggered: root.bar.openCard(root.card, root) }

    HoverHandler { cursorShape: Qt.PointingHandCursor }
    TapHandler { acceptedButtons: Qt.RightButton; onTapped: root.rightClicked() }
    WheelHandler { acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad; onWheel: e => root.scrolled(e.angleDelta.y > 0 ? 1 : -1) }
}
