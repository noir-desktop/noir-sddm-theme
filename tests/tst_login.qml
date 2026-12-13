import QtQuick
import QtTest
import "../Components/login.js" as Login

TestCase {
    name: "Login"

    function test_initial_state_is_idle_without_error() {
        var state = Login.initialState()
        compare(state.busy, false)
        compare(state.error, "")
    }

    function test_submit_marks_busy_and_clears_error() {
        var next = Login.reduce({ busy: false, error: "Wrong password. Try again." }, "submit")
        compare(next.busy, true)
        compare(next.error, "")
    }

    function test_failed_releases_and_shows_error() {
        var next = Login.reduce({ busy: true, error: "" }, "failed")
        compare(next.busy, false)
        compare(next.error, "Wrong password. Try again.")
    }

    function test_succeeded_stays_busy_without_error() {
        var next = Login.reduce({ busy: true, error: "" }, "succeeded")
        compare(next.busy, true)
        compare(next.error, "")
    }

    function test_events_apply_from_any_state() {
        compare(Login.reduce({ busy: true, error: "Wrong password. Try again." }, "submit").busy, true)
        compare(Login.reduce({ busy: false, error: "" }, "failed").error, "Wrong password. Try again.")
        compare(Login.reduce({ busy: false, error: "Wrong password. Try again." }, "succeeded").busy, true)
        compare(Login.reduce({ busy: false, error: "Wrong password. Try again." }, "succeeded").error, "")
    }

    function test_reduce_does_not_mutate_input() {
        var state = { busy: false, error: "" }
        var next = Login.reduce(state, "submit")
        verify(next !== state)
        compare(state.busy, false)
        compare(state.error, "")
    }

    function test_unknown_event_returns_equal_copy() {
        var state = { busy: true, error: "" }
        var next = Login.reduce(state, "bogus")
        verify(next !== state)
        compare(next.busy, state.busy)
        compare(next.error, state.error)
    }

    function test_can_attempt_needs_user_and_password() {
        compare(Login.canAttempt("nando", "secret"), true)
    }

    function test_can_attempt_rejects_empty_user() {
        compare(Login.canAttempt("", "secret"), false)
        compare(Login.canAttempt(undefined, "secret"), false)
        compare(Login.canAttempt(null, "secret"), false)
    }

    function test_can_attempt_rejects_empty_password() {
        compare(Login.canAttempt("nando", ""), false)
        compare(Login.canAttempt("nando", undefined), false)
        compare(Login.canAttempt("nando", null), false)
    }
}
