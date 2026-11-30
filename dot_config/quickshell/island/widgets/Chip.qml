import QtQuick
import QtQuick.Controls.Basic as C
import qs.services

// Small pill button; checkable for filters
C.AbstractButton {
    id: root
    property color tint: Theme.fg
    horizontalPadding: 7
    verticalPadding: 0
    implicitHeight: 24
    focusPolicy: Qt.NoFocus
    background: Rectangle {
        radius: height / 2
        color: root.checked || root.pressed ? Theme.primary : Qt.alpha(Theme.fg, root.hovered ? 0.2 : 0.11)
    }
    contentItem: Label { text: root.text; font.pixelSize: 12; textFormat: Text.PlainText; color: root.checked || root.pressed ? Theme.onPrimary : root.tint }
    HoverHandler { cursorShape: Qt.PointingHandCursor }
}
