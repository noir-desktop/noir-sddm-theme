import QtQuick
import QtQuick.Effects
import "avatar.js" as AvatarLogic

Column {
    id: root
    spacing: Theme.gap

    // qmllint disable unqualified
    property var usersModel: userModel
    // qmllint disable unqualified
    property int lastUserIndex: userModel.lastIndex

    readonly property var currentEntry: users.currentItem

    readonly property string userName: currentEntry ? currentEntry.entryName : ""
    readonly property string userRealName: currentEntry ? currentEntry.entryRealName : ""
    readonly property string userIcon: currentEntry ? currentEntry.entryIcon : ""

    readonly property var candidates: AvatarLogic.avatarCandidates(root.userIcon, root.userName)
    property int candidateIndex: 0

    ListView {
        id: users
        visible: false
        model: root.usersModel
        currentIndex: root.lastUserIndex
        delegate: Item {
            readonly property string entryName: model.name
            readonly property string entryRealName: model.realName
            readonly property string entryIcon: model.icon
        }
    }

    Item {
        id: circle
        anchors.horizontalCenter: parent.horizontalCenter
        width: Theme.avatarSize
        height: Theme.avatarSize

        Rectangle {
            id: background
            anchors.fill: parent
            radius: width / 2
            color: Theme.surface
            border.width: 1
            border.color: Theme.border
        }

        TintedIcon {
            id: fallback
            anchors.centerIn: parent
            iconSize: 64
            source: "../Assets/icons/user.svg"
            color: Theme.mutedForeground
            visible: root.candidates[root.candidateIndex] === ""
        }

        Image {
            id: photo
            anchors.fill: parent
            source: root.candidates[root.candidateIndex]
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            visible: false
            onStatusChanged: {
                if (status === Image.Error && root.candidateIndex < root.candidates.length - 1) {
                    root.candidateIndex += 1
                }
            }
        }

        Rectangle {
            id: mask
            anchors.fill: parent
            radius: width / 2
            visible: false
        }

        MultiEffect {
            anchors.fill: parent
            source: photo
            maskEnabled: true
            maskSource: mask
            visible: photo.status === Image.Ready
        }
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: AvatarLogic.displayName(root.userRealName, root.userName)
        visible: text !== ""
        color: Theme.foreground
        font.family: Theme.fontFamily
        font.weight: 600
        font.pixelSize: Theme.nameSize
    }
}
