import QtQml
import QtQuick
import QtQuick.Window
import "Components"
import "Components/animations.js" as AnimLogic
import "Components/screen.js" as ScreenLogic
import "Components/sessions.js" as SessionLogic
import "Components/wallpaper.js" as Wallpaper

Rectangle {
    id: root
    color: Theme.background

    Binding {
        target: Theme
        property: "animations"
        // qmllint disable unqualified
        value: AnimLogic.animationsEnabled(config.Animations)
    }

    EntryFade {
        target: root
        enabled: Theme.animations
        duration: Theme.enterDuration
    }

    // qmllint disable unqualified
    readonly property string backgroundName: Wallpaper.pickWallpaper(Wallpaper.parseList(config.Backgrounds), config.Background, Math.random())
    // qmllint disable missing-property
    readonly property string primaryName: Qt.application.screens.length > 0 ? Qt.application.screens[0].name : ""
    readonly property bool isPrimary: ScreenLogic.isPrimaryScreen(Screen.name, root.primaryName)

    Image {
        id: backdrop
        anchors.fill: parent
        source: root.backgroundName === "" ? "" : "Backgrounds/" + root.backgroundName
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        visible: status !== Image.Error && root.backgroundName !== ""
    }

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
            id: avatar
            anchors.horizontalCenter: parent.horizontalCenter
        }

        PasswordField {
            id: password
            anchors.horizontalCenter: parent.horizontalCenter
            busy: loginController.busy
            errorText: loginController.errorText
            // qmllint disable unqualified
            capsLock: typeof keyboard !== "undefined" && keyboard.capsLock === true
            nextTabItem: sessionPill
            prevTabItem: powerBar.lastButton ? powerBar.lastButton : sessionPill
            onAccepted: function(typed) {
                loginController.attempt(typed)
            }
        }
    }

    PowerBar {
        id: powerBar
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: Theme.edge
        visible: root.isPrimary
        nextTabItem: password.inputItem
        prevTabItem: sessionPill
        // qmllint disable unqualified
        backend: sddm
    }

    SessionPill {
        id: sessionPill
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.margins: Theme.edge
        visible: root.isPrimary
        KeyNavigation.tab: powerBar.firstButton ? powerBar.firstButton : password.inputItem
        KeyNavigation.backtab: password.inputItem
        // qmllint disable unqualified
        model: sessionModel
    }

    LoginController {
        id: loginController
        // qmllint disable unqualified
        backend: sddm
        userName: avatar.userName
        sessionIndex: sessionPill.currentIndex
        onSucceeded: password.text = ""
    }

    Component.onCompleted: {
        // qmllint disable unqualified
        if (typeof sessionModel !== "undefined") {
            sessionPill.currentIndex = SessionLogic.clampIndex(sessionModel.lastIndex, sessionPill.count)
        }
        if (root.isPrimary) {
            password.focusField()
        }
    }

    Connections {
        target: root.Window.window
        function onActiveChanged() {
            if (root.Window.window.active && root.isPrimary) {
                password.focusField()
            }
        }
    }
}
