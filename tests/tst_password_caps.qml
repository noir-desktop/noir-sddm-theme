import QtQuick
import QtTest
import "../Components"
import "../vendor/noir-ui/qml" as NoirUi

TestCase {
    name: "PasswordCaps"

    Component {
        id: fieldFactory
        PasswordField {
        }
    }

    function test_caps_shows_warning_without_changing_height() {
        var field = fieldFactory.createObject(null, { capsLock: true })
        verify(field !== null)
        compare(field.height, Theme.fieldHeight + 24)
        verify(field.errorLineItem !== null)
        verify(field.errorLineItem.visible)
        compare(field.statusTextItem.text, "Caps Lock is on")
        compare(field.statusTextItem.color, Theme.warning)
        compare(field.statusTextItem.Accessible.name, "Caps Lock is on")
        field.destroy()
    }

    function test_warning_disappears_when_caps_off() {
        var field = fieldFactory.createObject(null, { capsLock: true })
        verify(field !== null)
        var idle = field.height
        verify(field.errorLineItem.visible)
        field.capsLock = false
        verify(!field.errorLineItem.visible)
        compare(field.height, idle)
        field.destroy()
    }

    function test_error_wins_over_caps() {
        var field = fieldFactory.createObject(null, { capsLock: true })
        verify(field !== null)
        field.errorText = "Wrong password. Try again."
        compare(field.statusTextItem.text, "Wrong password. Try again.")
        compare(field.statusTextItem.color, Theme.error)
        field.destroy()
    }

    function test_border_ignores_caps_lock() {
        var field = fieldFactory.createObject(null, { capsLock: true })
        verify(field !== null)
        verify(field.inputItem !== null)
        compare(field.inputItem.background.border.color, NoirUi.Theme.outline)
        field.destroy()
    }
}
