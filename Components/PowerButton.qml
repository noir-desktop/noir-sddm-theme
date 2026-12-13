import QtQuick
import QtQuick.Controls.Basic

AbstractButton {
    id: root
    width: 44
    height: 44

    property string iconName: ""
    property string label: ""

    Accessible.role: Accessible.Button
    Accessible.name: root.label

    opacity: enabled && hovered ? 0.85 : 1.0

    Keys.onEnterPressed: root.clicked()
    Keys.onReturnPressed: root.clicked()

    background: Rectangle {
        radius: width / 2
        color: root.pressed ? Theme.border : Theme.surface
        border.width: root.visualFocus ? 2 : 1
        border.color: root.visualFocus ? Theme.foreground : Theme.border
    }

    contentItem: TintedIcon {
        iconSize: 16
        source: "../Assets/icons/" + root.iconName + ".svg"
        color: !root.enabled ? Theme.faintForeground : Theme.mutedForeground
    }
}
