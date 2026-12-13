import QtQuick
import QtTest
import "../Components/submit.js" as Submit

TestCase {
    name: "Password"

    function test_empty_cannot_submit() {
        compare(Submit.canSubmit("", false), false)
    }

    function test_text_can_submit() {
        compare(Submit.canSubmit("s", false), true)
    }

    function test_busy_cannot_submit() {
        compare(Submit.canSubmit("secret", true), false)
    }

    function test_busy_empty_cannot_submit() {
        compare(Submit.canSubmit("", true), false)
    }
}
