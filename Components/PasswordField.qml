import QtQuick
import QtQuick.Controls.Basic
import "submit.js" as SubmitLogic

Item {
    id: root
    width: Theme.fieldWidth
    height: Theme.fieldHeight

    signal accepted(string password)

    property bool busy: false
    property alias text: field.text
    readonly property bool submittable: SubmitLogic.canSubmit(field.text, root.busy)

    function focusField() {
        field.forceActiveFocus()
    }

    function submit() {
        if (root.submittable) {
            root.accepted(field.text)
        }
    }

    TextField {
        id: field
        anchors.fill: parent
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
            border.color: field.activeFocus ? Theme.primary : Theme.border
        }
    }

    Button {
        id: submit
        width: 32
        height: 32
        anchors.right: parent.right
        anchors.rightMargin: 6
        anchors.verticalCenter: parent.verticalCenter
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

        contentItem: TintedIcon {
            anchors.centerIn: parent
            iconSize: 16
            source: "../Assets/icons/arrow-right.svg"
            color: !submit.enabled ? Theme.faintForeground : Theme.background
        }
    }
}
