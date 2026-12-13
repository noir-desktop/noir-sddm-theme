import QtQuick
import QtQuick.Window
import QtTest
import "../Components"

TestCase {
    name: "PowerBar"

    QtObject {
        id: fake
        property bool canPowerOff: true
        property bool canReboot: true
        property bool canSuspend: true
        property int powerOffCount: 0
        property int rebootCount: 0
        property int suspendCount: 0
        function powerOff() { powerOffCount += 1 }
        function reboot() { rebootCount += 1 }
        function suspend() { suspendCount += 1 }
    }

    Component {
        id: stageFactory
        Window {
            visible: true
            width: 400
            height: 200
            property alias bar: bar
            PowerBar {
                id: bar
                anchors.centerIn: parent
            }
        }
    }

    function resetFake(power, reboot, suspend) {
        fake.canPowerOff = power
        fake.canReboot = reboot
        fake.canSuspend = suspend
        fake.powerOffCount = 0
        fake.rebootCount = 0
        fake.suspendCount = 0
    }

    function makeBar(power, reboot, suspend) {
        resetFake(power, reboot, suspend)
        var win = stageFactory.createObject(null, {})
        verify(win !== null)
        win.bar.backend = fake
        return win
    }

    function activate(win) {
        win.requestActivate()
        tryVerify(function() { return win.active }, 2000)
    }

    function buttonFor(win, id) {
        var found = null
        for (var i = 0; i < win.bar.buttonRepeater.count; i++) {
            var item = win.bar.buttonRepeater.itemAt(i)
            if (item.objectName === "power-" + id) {
                found = item
            }
        }
        verify(found !== null)
        return found
    }

    function test_click_calls_each_action_once() {
        var win = makeBar(true, true, true)
        activate(win)
        var off = buttonFor(win, "poweroff")
        mouseClick(off, off.width / 2, off.height / 2)
        compare(fake.powerOffCount, 1)
        compare(fake.rebootCount, 0)
        compare(fake.suspendCount, 0)
        var reboot = buttonFor(win, "reboot")
        mouseClick(reboot, reboot.width / 2, reboot.height / 2)
        compare(fake.rebootCount, 1)
        var suspend = buttonFor(win, "suspend")
        mouseClick(suspend, suspend.width / 2, suspend.height / 2)
        compare(fake.suspendCount, 1)
        win.destroy()
    }

    function test_keyboard_activates_focused_button_once() {
        var win = makeBar(true, true, true)
        activate(win)
        var off = buttonFor(win, "poweroff")
        off.forceActiveFocus()
        tryVerify(function() { return off.activeFocus }, 2000)
        keyClick(Qt.Key_Enter)
        compare(fake.powerOffCount, 1)
        keyClick(Qt.Key_Space)
        compare(fake.powerOffCount, 2)
        compare(fake.rebootCount, 0)
        compare(fake.suspendCount, 0)
        win.destroy()
    }

    function test_tab_skips_disabled_button() {
        var win = makeBar(true, false, true)
        activate(win)
        var reboot = buttonFor(win, "reboot")
        verify(!reboot.enabled)
        var off = buttonFor(win, "poweroff")
        off.forceActiveFocus()
        tryVerify(function() { return off.activeFocus }, 2000)
        keyClick(Qt.Key_Tab)
        var suspend = buttonFor(win, "suspend")
        tryVerify(function() { return suspend.activeFocus }, 2000)
        mouseClick(reboot, reboot.width / 2, reboot.height / 2)
        compare(fake.rebootCount, 0)
        win.destroy()
    }

    function test_accessible_names_and_size() {
        var win = makeBar(true, true, true)
        activate(win)
        var off = buttonFor(win, "poweroff")
        var reboot = buttonFor(win, "reboot")
        var suspend = buttonFor(win, "suspend")
        compare(off.Accessible.name, "Power off")
        compare(reboot.Accessible.name, "Restart")
        compare(suspend.Accessible.name, "Suspend")
        compare(off.width, 36)
        compare(off.height, 36)
        compare(reboot.width, 36)
        compare(suspend.width, 36)
        win.destroy()
    }
}
