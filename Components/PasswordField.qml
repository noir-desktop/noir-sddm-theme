import QtQuick
import QtQuick.Controls.Basic
import "status.js" as StatusLogic
import "submit.js" as SubmitLogic
import "ui" as Ui

Item {
    id: root
    width: Theme.fieldWidth
    height: Theme.fieldHeight + 24

    signal accepted(string password)

    property bool busy: false
    property string errorText: ""
    property bool capsLock: false
    property alias text: field.text
    property alias inputItem: field
    property Item nextTabItem: null
    property Item prevTabItem: null
    readonly property alias errorLineItem: errorLine
    readonly property alias statusTextItem: statusText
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

    Ui.TextField {
        id: field
        objectName: "passwordInput"
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: Theme.fieldHeight
        KeyNavigation.tab: root.nextTabItem
        KeyNavigation.backtab: root.prevTabItem
        enabled: !root.busy
        error: root.errorText !== ""
        echoMode: TextInput.Password
        placeholderText: "Password"
        font.family: Theme.fontFamily
        font.weight: 400
        font.pixelSize: Theme.fieldSize
        leftPadding: 20
        rightPadding: 46
        Accessible.name: "Password"
        onAccepted: root.submit()
    }

    Ui.Button {
        id: submit
        size: "md"
        variant: "primary"
        anchors.right: parent.right
        anchors.rightMargin: 6
        anchors.verticalCenter: field.verticalCenter
        focusPolicy: Qt.NoFocus
        enabled: root.submittable
        iconName: "arrow-right"
        accessibleName: "Sign in"
        onClicked: root.submit()
    }

    Item {
        id: errorLine
        objectName: "errorLine"
        anchors.top: field.bottom
        anchors.topMargin: 4
        anchors.left: parent.left
        anchors.right: parent.right
        height: 20
        readonly property var status: StatusLogic.statusLine(root.errorText, root.capsLock)
        visible: status.kind !== "none"

        Row {
            anchors.centerIn: parent
            spacing: 8

            Ui.Icon {
                anchors.verticalCenter: parent.verticalCenter
                width: 16
                height: 16
                name: errorLine.status.kind === "caps" ? "chevron-up" : "circle-alert"
                tint: errorLine.status.kind === "caps" ? Theme.warning : Theme.error
            }

            Text {
                id: statusText
                objectName: "statusText"
                anchors.verticalCenter: parent.verticalCenter
                text: errorLine.status.text
                color: errorLine.status.kind === "caps" ? Theme.warning : Theme.error
                font.family: Theme.fontFamily
                font.weight: 500
                font.pixelSize: Theme.fieldSize
                Accessible.name: errorLine.status.text
            }
        }
    }
}
