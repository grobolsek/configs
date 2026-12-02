import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import qs.services
import qs.cards as Cards

// A floating pill. When `cardName` is set, a card grows out of its bottom edge
// and the two read as one shape (concave corners where they meet).
Item {
    id: root
    required property var bar
    property bool active: true
    property real headerWidth: 100
    property string cardName: ""
    property real anchorX: width / 2           // where on the pill the card hangs
    property real toastX: width / 2            // same, for notification popups
    readonly property real hangX: cardName === "Toast" ? toastX : anchorX
    readonly property bool open: cardName !== "" && active
    readonly property bool hovered: hover.hovered
    default property alias content: header.data

    readonly property real r: Theme.barHeight / 2
    readonly property real cardW: loader.item ? loader.item.implicitWidth + 32 : 0
    readonly property real cardH: loader.item ? loader.item.implicitHeight + 24 : 0
    // card position: under the widget, snapped flush to a pill end when close to it
    readonly property real cardX: {
        const x = Math.max(0, Math.min(width - cardW, hangX - cardW / 2));
        return x < r * 2 ? 0 : x > width - cardW - r * 2 ? width - cardW : x;
    }
    readonly property bool flushL: open && cardX < 1
    readonly property bool flushR: open && cardX + cardW > width - 1
    readonly property alias tongue: tongue

    visible: active
    width: active ? Math.max(headerWidth, open ? cardW : 0) : 0
    height: active ? Theme.barHeight + tongue.height : 0
    Behavior on width { NumberAnimation { duration: 340; easing.type: Easing.OutBack; easing.overshoot: 0.7 } }

    HoverHandler { id: hover }

    // shape (with one shared shadow), content goes on top
    Item {
        anchors.fill: parent
        layer.enabled: root.active
        layer.effect: MultiEffect { shadowEnabled: true; shadowColor: "#000000"; shadowOpacity: 0.55; shadowBlur: 0.5; shadowVerticalOffset: 3; autoPaddingEnabled: true }
        Rectangle {
            width: parent.width; height: Theme.barHeight
            color: Theme.surface
            radius: root.r
            // square while the card hangs flush on that end
            bottomLeftRadius: tongue.height > 1 && tongue.x < 1 ? 0 : root.r
            bottomRightRadius: tongue.height > 1 && tongue.x + tongue.width > root.width - 1 ? 0 : root.r
        }
        Rectangle {
            x: tongue.x; y: tongue.y; width: tongue.width; height: tongue.height
            color: Theme.surface
            bottomLeftRadius: Math.min(20, height / 2); bottomRightRadius: bottomLeftRadius
        }
        Fillet { x: tongue.x - s; visible: tongue.height > 1 && tongue.x >= 1 }
        Fillet { mirror: true; x: tongue.x + tongue.width; visible: tongue.height > 1 && tongue.x + tongue.width <= root.width - 1 }
    }

    Item { id: header; width: parent.width; height: Theme.barHeight; clip: true }

    Item {
        id: tongue
        x: root.cardX; y: Theme.barHeight - (height > 0 ? 1 : 0)
        width: root.cardW
        height: root.open ? root.cardH : 0
        clip: true
        Behavior on height { NumberAnimation { duration: 320; easing.type: Easing.OutCubic } }
        Behavior on x { enabled: root.open && tongue.height > 1; NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }

        Loader {
            id: loader
            x: 16; y: 8
            opacity: root.open ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 200 } }
            // keep the old card while it shrinks away
            property string shown: ""
            sourceComponent: cards[shown] ?? null
            // referenced here (not by file name) so saving a card reloads the bar
            readonly property var cards: ({ Calendar: calendarC, System: systemC, Audio: audioC, MediaCard: mediaC, Claude: claudeC, Notifications: notifC, Audit: auditC, Toast: toastC })
            Component { id: calendarC; Cards.Calendar {} }
            Component { id: systemC; Cards.System {} }
            Component { id: audioC; Cards.Audio {} }
            Component { id: mediaC; Cards.MediaCard {} }
            Component { id: claudeC; Cards.Claude {} }
            Component { id: notifC; Cards.Notifications {} }
            Component { id: auditC; Cards.Audit {} }
            Component { id: toastC; Cards.Toast {} }
            Connections {
                target: root
                function onCardNameChanged() { if (root.cardName !== "") loader.shown = root.cardName; }
            }
        }
        onHeightChanged: if (height === 0 && !root.open) loader.shown = ""
    }

    component Fillet: Shape {
        id: f
        property bool mirror: false
        readonly property real s: Math.min(12, tongue.height / 2)
        width: s; height: s; y: Theme.barHeight - 1
        preferredRendererType: Shape.CurveRenderer
        transform: Scale { origin.x: f.width / 2; xScale: f.mirror ? -1 : 1 }
        ShapePath {
            fillColor: Theme.surface; strokeWidth: -1
            startX: 0; startY: 0
            PathLine { x: f.s; y: 0 }
            PathLine { x: f.s; y: f.s }
            PathArc { x: 0; y: 0; radiusX: f.s; radiusY: f.s; direction: PathArc.Counterclockwise }
        }
    }
}
