import QtQuick
import QtQuick.Controls.Basic
import "ui" as Ui

AbstractButton {
    id: root
    width: 36
    height: 36

    property string iconName: ""
    property string label: ""

    Accessible.role: Accessible.Button
    Accessible.name: root.label

    opacity: !enabled ? 1.0 : (root.pressed ? 0.7 : (hovered ? 0.85 : 1.0))

    Keys.onEnterPressed: root.clicked()
    Keys.onReturnPressed: root.clicked()

    background: Rectangle {
        radius: width / 2
        color: "transparent"
        border.width: root.visualFocus ? 2 : 0
        border.color: Theme.foreground
    }

    contentItem: Item {
        Ui.Icon {
            anchors.centerIn: parent
            width: 16
            height: 16
            name: root.iconName
            tint: !root.enabled ? Theme.faintForeground : Theme.foreground
        }
    }
}
