import QtQuick
import QtQuick.Window
import "Components"
import "Components/screen.js" as ScreenLogic

Rectangle {
    id: root
    color: Theme.background

    // qmllint disable missing-property
    readonly property string primaryName: Qt.application.screens.length > 0 ? Qt.application.screens[0].name : ""
    readonly property bool isPrimary: ScreenLogic.isPrimaryScreen(Screen.name, root.primaryName)

    Column {
        id: column
        visible: root.isPrimary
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

    Component.onCompleted: {
        if (root.isPrimary) {
            password.focusField()
        }
    }
}
