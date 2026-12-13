import QtQuick
import QtTest
import "../Components/screen.js" as ScreenLogic

TestCase {
    name: "Screen"

    function test_same_name_is_primary() {
        compare(ScreenLogic.isPrimaryScreen("eDP-1", "eDP-1"), true)
    }

    function test_other_name_is_not_primary() {
        compare(ScreenLogic.isPrimaryScreen("HDMI-A-1", "eDP-1"), false)
    }

    function test_empty_names_are_not_primary() {
        compare(ScreenLogic.isPrimaryScreen("", "eDP-1"), false)
        compare(ScreenLogic.isPrimaryScreen("eDP-1", ""), false)
        compare(ScreenLogic.isPrimaryScreen("", ""), false)
    }
}
