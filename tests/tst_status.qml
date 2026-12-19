import QtQuick
import QtTest
import "../Components/status.js" as StatusLogic

TestCase {
    name: "Status"

    function test_error_wins_over_caps_lock() {
        var line = StatusLogic.statusLine("Wrong password. Try again.", true)
        compare(line.kind, "error")
        compare(line.text, "Wrong password. Try again.")
    }

    function test_caps_lock_alone_shows_notice() {
        var line = StatusLogic.statusLine("", true)
        compare(line.kind, "caps")
        compare(line.text, "Caps Lock is on")
    }

    function test_caps_lock_with_missing_error() {
        compare(StatusLogic.statusLine(undefined, true).kind, "caps")
        compare(StatusLogic.statusLine(null, true).kind, "caps")
    }

    function test_nothing_on_shows_none() {
        var line = StatusLogic.statusLine("", false)
        compare(line.kind, "none")
        compare(line.text, "")
    }

    function test_non_boolean_caps_lock_shows_none() {
        compare(StatusLogic.statusLine("", undefined).kind, "none")
        compare(StatusLogic.statusLine("", "true").kind, "none")
        compare(StatusLogic.statusLine("", 1).kind, "none")
    }
}
