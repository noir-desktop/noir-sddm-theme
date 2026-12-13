import QtQuick
import QtTest
import "../Components"

TestCase {
    name: "AvatarWiring"

    ListModel {
        id: noUsers
    }

    ListModel {
        id: oneUser
        ListElement { name: "nando"; realName: "Nando Moreira"; icon: "" }
    }

    ListModel {
        id: brokenIconUser
        ListElement { name: "nando"; realName: ""; icon: "file:///nonexistent-face.png" }
    }

    Component {
        id: avatarFactory
        Avatar {
        }
    }

    function test_empty_model_shows_fallback() {
        var avatar = avatarFactory.createObject(null, {
            "usersModel": noUsers,
            "lastUserIndex": -1
        })
        verify(avatar !== null)
        compare(avatar.userName, "")
        compare(avatar.candidates, [""])
        compare(avatar.candidates[avatar.candidateIndex], "")
        avatar.destroy()
    }

    function test_populated_model_falls_back_to_icon() {
        var avatar = avatarFactory.createObject(null, {
            "usersModel": oneUser,
            "lastUserIndex": 0
        })
        verify(avatar !== null)
        compare(avatar.userName, "nando")
        compare(avatar.userRealName, "Nando Moreira")
        // No face on disk: the AccountsService file is missing, so the
        // chain ends on the bundled user icon.
        tryVerify(function() { return avatar.candidates[avatar.candidateIndex] === "" }, 2000)
        avatar.destroy()
    }

    function test_unknown_last_user_falls_back_to_first() {
        var avatar = avatarFactory.createObject(null, {
            "usersModel": oneUser,
            "lastUserIndex": -1
        })
        verify(avatar !== null)
        compare(avatar.userName, "nando")
        compare(avatar.userRealName, "Nando Moreira")
        avatar.destroy()
    }

    function test_last_user_name_fills_login_when_model_empty() {
        var avatar = avatarFactory.createObject(null, {
            "usersModel": noUsers,
            "lastUserIndex": -1,
            "lastUserName": "nando"
        })
        verify(avatar !== null)
        compare(avatar.userName, "nando")
        avatar.destroy()
    }

    function test_missing_icon_file_advances_chain() {
        var avatar = avatarFactory.createObject(null, {
            "usersModel": brokenIconUser,
            "lastUserIndex": 0
        })
        verify(avatar !== null)
        tryVerify(function() { return avatar.candidates[avatar.candidateIndex] === "" }, 2000)
        avatar.destroy()
    }
}
