import QtQuick
import QtTest

TestCase {
    name: "Fonts"

    FontLoader {
        id: regular
        source: "../Fonts/Inter-Regular.ttf"
    }

    FontLoader {
        id: medium
        source: "../Fonts/Inter-Medium.ttf"
    }

    FontLoader {
        id: semibold
        source: "../Fonts/Inter-SemiBold.ttf"
    }

    FontLoader {
        id: bold
        source: "../Fonts/Inter-Bold.ttf"
    }

    TextMetrics {
        id: metrics
        font.family: "Inter"
        text: "Noir 12:34"
    }

    function measure(weight) {
        metrics.font.weight = weight
        return metrics.advanceWidth
    }

    function test_fonts_load() {
        verify(regular.status === FontLoader.Ready, "regular status=" + regular.status)
        verify(medium.status === FontLoader.Ready, "medium status=" + medium.status)
        verify(semibold.status === FontLoader.Ready, "semibold status=" + semibold.status)
        verify(bold.status === FontLoader.Ready, "bold status=" + bold.status)
        compare(regular.name, "Inter")
        compare(medium.name, "Inter")
        compare(semibold.name, "Inter")
        compare(bold.name, "Inter")
    }

    function test_weights_differ() {
        var w400 = measure(400)
        var w500 = measure(500)
        var w600 = measure(600)
        var w700 = measure(700)
        verify(w400 !== w500, "400 and 500 measure the same: " + w400)
        verify(w500 !== w600, "500 and 600 measure the same: " + w500)
        verify(w600 !== w700, "600 and 700 measure the same: " + w600)
    }
}
