import QtQuick
import QtTest
import "../Components"

TestCase {
    name: "EntryFade"
    when: windowShown

    Item {
        id: stillTarget
        opacity: 1
    }

    EntryFade {
        id: still
        target: stillTarget
        enabled: false
        duration: 80
    }

    Item {
        id: zeroTarget
        opacity: 1
    }

    EntryFade {
        id: zero
        target: zeroTarget
        enabled: true
        duration: 0
    }

    function test_fade_runs_then_finishes() {
        var holder = Qt.createQmlObject("import QtQuick; import \"../Components\"; Item {"
            + " property alias target: t; property alias fade: f;"
            + " Item { id: t; opacity: 1 }"
            + " EntryFade { id: f; target: t; enabled: true; duration: 80 } }", this)
        compare(holder.target.opacity, 0)
        compare(holder.fade.running, true)
        wait(200)
        compare(holder.target.opacity, 1)
        compare(holder.fade.running, false)
        holder.destroy()
    }

    function test_disabled_leaves_target_visible() {
        compare(stillTarget.opacity, 1)
        compare(still.running, false)
    }

    function test_zero_duration_behaves_as_disabled() {
        compare(zeroTarget.opacity, 1)
        compare(zero.running, false)
    }
}
