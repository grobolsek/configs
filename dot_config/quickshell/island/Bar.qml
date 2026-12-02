import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.services
import qs.widgets

PanelWindow {
    id: bar
    required property var modelData
    screen: modelData

    readonly property bool island: Settings.mode === "island"
    // other monitors only show the middle pill (all do if the main one is unplugged)
    readonly property bool main: !Settings.mainPresent || screen.name === Settings.mainMonitor
    property bool expanded: false
    property string card: ""
    property string cardPill: ""
    readonly property bool hovered: center.hovered || left.hovered || right.hovered
    readonly property bool contentShown: !island || expanded
    readonly property bool flashing: Flash.active && card === "" && !(island && expanded)

    anchors { top: true; left: true; right: true }
    implicitHeight: 480
    color: "transparent"
    // windows start 8 px (gaps_out) below this, i.e. 41 px from the top
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: Theme.barTop + Theme.barHeight - 2
    WlrLayershell.namespace: "qs-island"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    // Only the pills and the open card take input; everything else is click-through.
    mask: Region {
        Region { x: center.x; y: center.y; width: center.width; height: Theme.barHeight }
        Region { x: center.x + center.tongue.x; y: center.y + Theme.barHeight; width: center.tongue.width; height: center.tongue.height }
        Region { x: left.x; y: left.y; width: left.width; height: left.active ? Theme.barHeight : 0 }
        Region { x: left.x + left.tongue.x; y: left.y + Theme.barHeight; width: left.tongue.width; height: left.active ? left.tongue.height : 0 }
        Region { x: right.x; y: right.y; width: right.width; height: right.active ? Theme.barHeight : 0 }
        Region { x: right.x + right.tongue.x; y: right.y + Theme.barHeight; width: right.tongue.width; height: right.active ? right.tongue.height : 0 }
    }

    function toggle() {
        if (island) { if (expanded) { closeCard(); expanded = false; } else { expanded = true; away.restart(); } }
        else Settings.setMode("island");
    }
    function closeCard() { card = ""; }
    function pillOf(item) {
        for (let p = item; p; p = p.parent) if (p === left || p === right || p === center) return p;
        return center;
    }
    readonly property bool hoverOpens: !island || expanded   // the small island expands on hover instead
    readonly property var zonePill: cardPill === "left" ? left : cardPill === "right" ? right : center
    // new notifications grow out of the right pill (pills) or the island
    readonly property var toastPill: island || !main ? center : right
    readonly property bool toast: Notifs.popups.some(p => p.screen === screen.name)
    function cardOf(p) { return card !== "" && zonePill === p ? card : toast && toastPill === p ? "Toast" : ""; }
    readonly property bool inZone: zonePill.hovered          // pointer on the open card or its pill
    function openCard(name, item) {
        const p = pillOf(item);
        p.anchorX = Qt.binding(() => p.width * 0 + item.mapToItem(p, item.width / 2, 0).x);
        cardPill = p === left ? "left" : p === right ? "right" : "center";
        card = name;
    }
    function openCardByName(name) {
        if (card === name) { closeCard(); return; }
        if (island) expanded = true;
        const onLeft = ["Calendar", "System"].includes(name);
        const p = island || !main || ["Calendar", "Audio"].includes(name) ? center : ["System", "Claude"].includes(name) ? left : right;
        p.anchorX = p.width * (onLeft ? 0.2 : 0.8);
        cardPill = p === left ? "left" : p === right ? "right" : "center";
        card = name;
        cardAway.interval = 2500; // opened without the pointer: leave it up for a moment
        cardAway.restart();
    }

    onExpandedChanged: if (expanded && !hovered) away.restart()
    onInZoneChanged: checkZone()
    Connections { target: Ui; function onDraggingChanged() { bar.checkZone(); } }
    function checkZone() {
        if (inZone || Ui.dragging) { cardAway.stop(); cardAway.interval = Settings.cardCloseAfter; }
        else if (card !== "") cardAway.restart();
    }
    onIslandChanged: { closeCard(); expanded = false; }
    onHoveredChanged: {
        if (hovered) { away.stop(); if (island && !expanded) dwell.restart(); }
        else { dwell.stop(); away.restart(); }
    }
    Timer { id: dwell; interval: Settings.hoverDwell; onTriggered: if (bar.hovered && bar.card === "" && bar.island && !bar.toast) bar.expanded = true }
    Timer { id: away; interval: Settings.collapseAfter; onTriggered: if (!bar.hovered) { bar.closeCard(); bar.expanded = false; } }
    Timer { id: cardAway; interval: Settings.cardCloseAfter; onTriggered: if (!bar.inZone && !Ui.dragging) bar.closeCard() }

    // ── left / right pills (pills mode) ─────────────────────────────────────
    Pill {
        id: left
        bar: bar
        active: !bar.island && bar.main
        x: 8; y: Theme.barTop
        headerWidth: leftRow.implicitWidth + 14
        cardName: bar.cardOf(left)
        LeftGroup { id: leftRow; bar: bar; x: 7; anchors.verticalCenter: parent.verticalCenter }
    }
    Pill {
        id: right
        bar: bar
        active: !bar.island && bar.main
        x: bar.width - width - 8; y: Theme.barTop
        headerWidth: rightRow.implicitWidth + 14
        cardName: bar.cardOf(right)
        toastX: width
        RightGroup { id: rightRow; bar: bar; anchors { right: parent.right; rightMargin: 7; verticalCenter: parent.verticalCenter } }
    }

    // ── centre pill: the island, or the workspaces in pills mode ────────────
    Pill {
        id: center
        bar: bar
        x: Math.round((bar.width - width) / 2); y: Theme.barTop
        headerWidth: bar.flashing ? Math.min(420, flashRow.implicitWidth + 30)
                   : !bar.island ? spaces.implicitWidth + 16
                   : bar.expanded ? full.implicitWidth : mini.implicitWidth + 22
        cardName: bar.cardOf(center)
        toastX: width / 2

        // click on an empty spot of the small island expands it
        MouseArea {
            anchors.fill: parent
            enabled: bar.island && !bar.expanded
            onClicked: bar.expanded = true
        }

        component Face: Item {
            property bool shown: false
            anchors.centerIn: parent
            opacity: shown ? 1 : 0
            visible: opacity > 0.01
            enabled: shown
            scale: shown ? 1 : 0.92
            Behavior on opacity { NumberAnimation { duration: 180 } }
            Behavior on scale { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
        }

        Face {
            id: mini
            shown: bar.island && !bar.expanded && !bar.flashing
            // both sides get the width of the longer one, so the workspaces stay centred
            readonly property real side: Math.max(miniClock.implicitWidth, miniIcons.implicitWidth)
            implicitWidth: side * 2 + miniWs.implicitWidth + 2 * (miniDot.implicitWidth + 8); implicitHeight: 24
            width: implicitWidth; height: 24
            Btn {
                id: miniClock
                anchors.left: parent.left
                bar: bar
                card: "Calendar"
                Label { text: Time.hm; height: parent.height }
            }
            Workspaces { id: miniWs; bar: bar; anchors.centerIn: parent }
            FullDot { id: miniDot; bar: bar; anchors.left: miniWs.right; anchors.leftMargin: 4 }
            Row {
                id: miniIcons
                anchors.right: parent.right
                Bell { bar: bar }
                Volume { bar: bar }
            }
        }

        Face {
            id: full
            shown: bar.island && bar.expanded
            // equal sides keep the workspaces exactly centred
            readonly property real side: Math.max(fl.implicitWidth, fr.implicitWidth)
            implicitWidth: Math.min(bar.width - 16, side * 2 + fc.implicitWidth + 40)
            width: parent.width; height: 24
            LeftGroup { id: fl; bar: bar; x: 8 }
            CenterGroup { id: fc; bar: bar; anchors.horizontalCenter: parent.horizontalCenter }
            RightGroup { id: fr; bar: bar; anchors.right: parent.right; anchors.rightMargin: 8 }
        }

        Face {
            shown: !bar.island && !bar.flashing
            width: spaces.implicitWidth; height: 24
            CenterGroup { id: spaces; bar: bar }
        }

        Face {
            shown: bar.flashing
            width: Math.min(390, flashRow.implicitWidth); height: 24
            Row {
                id: flashRow
                spacing: 8
                height: 24
                Icon { name: Flash.icon; color: Theme.secondary; height: 24 }
                Meter {
                    visible: Flash.value >= 0
                    width: 120
                    anchors.verticalCenter: parent.verticalCenter
                    value: Flash.value
                    tint: Theme.primary
                }
                Label { text: Flash.text; height: 24; width: Math.min(340, implicitWidth) }
            }
        }
    }
}
