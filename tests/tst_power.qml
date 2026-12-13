import QtQuick
import QtTest
import "../Components/power.js" as Power

TestCase {
    name: "Power"

    function test_all_enabled_in_order() {
        var actions = Power.powerActions({ canPowerOff: true, canReboot: true, canSuspend: true })
        compare(actions.length, 3)
        compare(actions[0].id, "poweroff")
        compare(actions[0].label, "Power off")
        compare(actions[0].icon, "power")
        compare(actions[0].enabled, true)
        compare(actions[1].id, "reboot")
        compare(actions[1].label, "Restart")
        compare(actions[1].icon, "rotate-cw")
        compare(actions[1].enabled, true)
        compare(actions[2].id, "suspend")
        compare(actions[2].label, "Suspend")
        compare(actions[2].icon, "moon")
        compare(actions[2].enabled, true)
    }

    function test_denied_capability_disables_only_that_action() {
        var actions = Power.powerActions({ canPowerOff: true, canReboot: true, canSuspend: false })
        compare(actions[0].enabled, true)
        compare(actions[1].enabled, true)
        compare(actions[2].enabled, false)
    }

    function test_missing_caps_disables_everything() {
        var fromUndefined = Power.powerActions(undefined)
        var fromNull = Power.powerActions(null)
        var fromEmpty = Power.powerActions({})
        for (var i = 0; i < 3; i++) {
            compare(fromUndefined[i].enabled, false)
            compare(fromNull[i].enabled, false)
            compare(fromEmpty[i].enabled, false)
        }
    }

    function test_non_true_counts_as_disabled() {
        var actions = Power.powerActions({ canPowerOff: 1, canReboot: "yes", canSuspend: 0 })
        compare(actions[0].enabled, false)
        compare(actions[1].enabled, false)
        compare(actions[2].enabled, false)
    }
}
