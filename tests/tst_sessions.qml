import QtQuick
import QtTest
import "../Components/sessions.js" as Sessions

TestCase {
    name: "Sessions"

    function test_clamp_keeps_valid_index() {
        compare(Sessions.clampIndex(1, 2), 1)
        compare(Sessions.clampIndex(0, 1), 0)
    }

    function test_clamp_falls_back_to_first() {
        compare(Sessions.clampIndex(-1, 2), 0)
        compare(Sessions.clampIndex(5, 2), 0)
        compare(Sessions.clampIndex(1.5, 2), 0)
        compare(Sessions.clampIndex(NaN, 2), 0)
        compare(Sessions.clampIndex(undefined, 2), 0)
    }

    function test_clamp_rejects_empty_or_bad_count() {
        compare(Sessions.clampIndex(0, 0), -1)
        compare(Sessions.clampIndex(1, 0), -1)
        compare(Sessions.clampIndex(0, undefined), -1)
        compare(Sessions.clampIndex(0, -2), -1)
    }

    function test_step_moves_and_wraps() {
        compare(Sessions.stepIndex(0, 2, 1), 1)
        compare(Sessions.stepIndex(1, 2, 1), 0)
        compare(Sessions.stepIndex(0, 2, -1), 1)
        compare(Sessions.stepIndex(1, 2, -1), 0)
    }

    function test_step_normalizes_before_moving() {
        compare(Sessions.stepIndex(-1, 2, 1), 1)
        compare(Sessions.stepIndex(9, 2, -1), 1)
    }

    function test_step_rejects_empty_count() {
        compare(Sessions.stepIndex(0, 0, 1), -1)
    }

    function test_label_keeps_name() {
        compare(Sessions.sessionLabel("niri"), "niri")
        compare(Sessions.sessionLabel("  umbriel  "), "umbriel")
    }

    function test_label_falls_back() {
        compare(Sessions.sessionLabel(""), "Session")
        compare(Sessions.sessionLabel("   "), "Session")
        compare(Sessions.sessionLabel(undefined), "Session")
        compare(Sessions.sessionLabel(null), "Session")
        compare(Sessions.sessionLabel(42), "Session")
    }
}
