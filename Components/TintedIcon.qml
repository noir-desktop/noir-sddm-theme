import QtQuick
import Qt5Compat.GraphicalEffects

Item {
    id: root

    property alias source: glyph.source
    property color color: Theme.mutedForeground
    property int iconSize: 16

    implicitWidth: iconSize
    implicitHeight: iconSize

    Image {
        id: glyph
        anchors.fill: parent
        fillMode: Image.PreserveAspectFit
    }

    Rectangle {
        id: tint
        anchors.fill: parent
        color: root.color
        visible: false
    }

    OpacityMask {
        anchors.fill: parent
        source: tint
        maskSource: glyph
        visible: glyph.status === Image.Ready
    }
}
