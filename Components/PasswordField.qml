import QtQuick
import QtQuick.Controls.Basic
import "submit.js" as SubmitLogic
import "ui" as Ui

Item {
    id: root
    width: Theme.fieldWidth
    height: Theme.fieldHeight + 24

    signal accepted(string password)

    property bool busy: false
    property string errorText: ""
    property alias text: field.text
    property alias inputItem: field
    property Item nextTabItem: null
    property Item prevTabItem: null
    readonly property alias errorLineItem: errorLine
    readonly property bool submittable: SubmitLogic.canSubmit(field.text, root.busy)

    function focusField() {
        field.forceActiveFocus()
    }

    function submit() {
        if (root.submittable) {
            root.accepted(field.text)
        }
    }

    onErrorTextChanged: {
        if (root.errorText !== "") {
            field.text = ""
            field.forceActiveFocus()
        }
    }

    TextField {
        id: field
        objectName: "passwordInput"
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: Theme.fieldHeight
        KeyNavigation.tab: root.nextTabItem
        KeyNavigation.backtab: root.prevTabItem
        enabled: !root.busy
        echoMode: TextInput.Password
        placeholderText: "Password"
        placeholderTextColor: Theme.mutedForeground
        color: Theme.foreground
        font.family: Theme.fontFamily
        font.weight: 400
        font.pixelSize: Theme.fieldSize
        leftPadding: 20
        rightPadding: 46
        verticalAlignment: TextInput.AlignVCenter
        Accessible.name: "Password"
        onAccepted: root.submit()

        background: Rectangle {
            radius: height / 2
            color: Theme.surface
            border.width: 1
            border.color: root.errorText !== "" ? Theme.error : (field.activeFocus ? Theme.primary : Theme.border)
        }
    }

    Button {
        id: submit
        width: 32
        height: 32
        anchors.right: parent.right
        anchors.rightMargin: 6
        anchors.verticalCenter: field.verticalCenter
        focusPolicy: Qt.NoFocus
        enabled: root.submittable
        opacity: enabled && hovered ? 0.85 : 1.0
        Accessible.name: "Sign in"
        onClicked: root.submit()

        background: Rectangle {
            radius: width / 2
            color: !submit.enabled ? Theme.border : Theme.primary
            border.width: submit.visualFocus ? 2 : 0
            border.color: Theme.foreground
        }

        contentItem: Item {
            Ui.Icon {
                anchors.centerIn: parent
                width: 16
                height: 16
                name: "arrow-right"
                tint: !submit.enabled ? Theme.faintForeground : Theme.background
            }
        }
    }

    Item {
        id: errorLine
        objectName: "errorLine"
        anchors.top: field.bottom
        anchors.topMargin: 4
        anchors.left: parent.left
        anchors.right: parent.right
        height: 20
        visible: root.errorText !== ""

        Row {
            anchors.centerIn: parent
            spacing: 8

            Ui.Icon {
                anchors.verticalCenter: parent.verticalCenter
                width: 16
                height: 16
                name: "circle-alert"
                tint: Theme.error
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.errorText
                color: Theme.error
                font.family: Theme.fontFamily
                font.weight: 500
                font.pixelSize: Theme.fieldSize
                Accessible.name: root.errorText
            }
        }
    }
}
