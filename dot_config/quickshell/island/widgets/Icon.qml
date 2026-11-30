import QtQuick
import qs.services

Text {
    property string name
    text: Icons.get(name)
    color: Theme.fg
    font.family: Theme.iconFont
    font.pixelSize: 16
    verticalAlignment: Text.AlignVCenter
    Behavior on color { ColorAnimation { duration: 200 } }
}
