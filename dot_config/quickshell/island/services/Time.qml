pragma Singleton
import QtQuick
import Quickshell

Singleton {
    readonly property var loc: Qt.locale()
    readonly property date now: clock.date
    readonly property string hm: Qt.formatDateTime(now, "HH:mm")
    readonly property string full: loc.toString(now, "HH:mm dddd dd. MM. yy")
    SystemClock { id: clock; precision: SystemClock.Minutes }
}
