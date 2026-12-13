import QtQuick
import QtTest
import "../Components/avatar.js" as AvatarLogic

TestCase {
    name: "Avatar"

    function test_candidates_prefer_icon() {
        var got = AvatarLogic.avatarCandidates("file:///faces/nando.png", "nando")
        compare(got.length, 3)
        compare(got[0], "file:///faces/nando.png")
        compare(got[1], "file:///var/lib/AccountsService/icons/nando")
        compare(got[2], "")
    }

    function test_candidates_prefix_local_path() {
        var got = AvatarLogic.avatarCandidates("/faces/nando.png", "nando")
        compare(got[0], "file:///faces/nando.png")
    }

    function test_candidates_skip_empty_icon() {
        var got = AvatarLogic.avatarCandidates("", "nando")
        compare(got.length, 2)
        compare(got[0], "file:///var/lib/AccountsService/icons/nando")
        compare(got[1], "")
    }

    function test_candidates_reject_unsafe_name() {
        compare(AvatarLogic.avatarCandidates("", "../root"), [""])
        compare(AvatarLogic.avatarCandidates("", "a/b"), [""])
        compare(AvatarLogic.avatarCandidates("", ""), [""])
    }

    function test_display_name() {
        compare(AvatarLogic.displayName("Nando Moreira", "nando"), "Nando Moreira")
        compare(AvatarLogic.displayName("", "nando"), "nando")
        compare(AvatarLogic.displayName("", ""), "")
    }
}
