import QtQuick
import QtTest
import "../Components/animations.js" as Animations

TestCase {
    name: "Animations"

    function test_enabled_when_missing_or_empty() {
        compare(Animations.animationsEnabled(undefined), true)
        compare(Animations.animationsEnabled(null), true)
        compare(Animations.animationsEnabled(""), true)
    }

    function test_enabled_for_truthy_text() {
        compare(Animations.animationsEnabled("true"), true)
        compare(Animations.animationsEnabled("TRUE"), true)
        compare(Animations.animationsEnabled("yes"), true)
        compare(Animations.animationsEnabled("1"), true)
        compare(Animations.animationsEnabled("anything else"), true)
    }

    function test_disabled_for_falsy_text() {
        compare(Animations.animationsEnabled("false"), false)
        compare(Animations.animationsEnabled(" False "), false)
        compare(Animations.animationsEnabled("0"), false)
        compare(Animations.animationsEnabled("no"), false)
        compare(Animations.animationsEnabled("off"), false)
    }

    function test_enabled_for_native_values() {
        compare(Animations.animationsEnabled(true), true)
        compare(Animations.animationsEnabled(false), false)
        compare(Animations.animationsEnabled(0), false)
    }

    function test_enter_duration() {
        compare(Animations.enterDuration(true), 300)
        compare(Animations.enterDuration(false), 0)
        compare(Animations.enterDuration(0), 0)
        compare(Animations.enterDuration(undefined), 0)
    }
}
