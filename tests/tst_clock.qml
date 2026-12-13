import QtQuick
import QtTest
import "../Components/clock.js" as Clock

TestCase {
    name: "Clock"

    function test_format_clock() {
        compare(Clock.formatClock(new Date(2026, 11, 13, 14, 3)), "14:03")
        compare(Clock.formatClock(new Date(2026, 11, 13, 0, 0)), "00:00")
    }

    function test_format_date() {
        compare(Clock.formatDate(new Date(2026, 11, 13, 14, 3)), "Sunday, December 13")
    }
}
