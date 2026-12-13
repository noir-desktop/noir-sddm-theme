import QtQuick
import QtQuick.Effects

Item {
    id: root

    property alias source: image.source
    property alias color: effect.colorizationColor
    property int iconSize: 16

    implicitWidth: iconSize
    implicitHeight: iconSize

    Image {
        id: image
        anchors.fill: parent
        fillMode: Image.PreserveAspectFit
        visible: false
    }

    MultiEffect {
        id: effect
        anchors.fill: parent
        source: image
        colorization: 1.0
        colorizationColor: Theme.mutedForeground
    }
}
