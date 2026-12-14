import QtQuick
import Qt5Compat.GraphicalEffects
import "avatar.js" as AvatarLogic
import "sessions.js" as SessionLogic
import "ui" as Ui

Column {
    id: root
    spacing: Theme.gap

    // qmllint disable unqualified
    property var usersModel: userModel
    // qmllint disable unqualified
    property int lastUserIndex: userModel.lastIndex
    // qmllint disable unqualified
    property string lastUserName: userModel.lastUser

    readonly property var currentEntry: {
        var at = SessionLogic.clampIndex(root.lastUserIndex, users.count)
        return at < 0 ? null : users.itemAt(at)
    }

    readonly property string userName: currentEntry !== null && currentEntry.entryName ? currentEntry.entryName : root.lastUserName
    readonly property string userRealName: currentEntry !== null ? currentEntry.entryRealName : ""
    readonly property string userIcon: currentEntry !== null ? currentEntry.entryIcon : ""

    readonly property var candidates: AvatarLogic.avatarCandidates(root.userIcon, root.userName)
    property int candidateIndex: 0

    Repeater {
        id: users
        model: root.usersModel
        delegate: Item {
            visible: false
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

        Ui.Icon {
            id: fallback
            anchors.centerIn: parent
            width: 64
            height: 64
            name: "user"
            tint: Theme.mutedForeground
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

        OpacityMask {
            anchors.fill: parent
            source: photo
            maskSource: background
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
