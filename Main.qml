import QtQuick
import "Components"

Rectangle {
    id: root
    color: Theme.background

    Column {
        anchors.centerIn: parent
        spacing: Theme.gap

        Clock {
            anchors.horizontalCenter: parent.horizontalCenter
        }

        Item {
            width: 1
            height: Theme.gapAboveAvatar - Theme.gap
        }

        Avatar {
            anchors.horizontalCenter: parent.horizontalCenter
        }

        PasswordField {
            id: password
            anchors.horizontalCenter: parent.horizontalCenter
        }
    }

    Component.onCompleted: password.focusField()
}
