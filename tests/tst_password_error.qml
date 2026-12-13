import QtQuick
import QtQuick.Window
import QtTest
import "../Components"

TestCase {
    name: "PasswordError"

    Component {
        id: fieldFactory
        PasswordField {
        }
    }

    Component {
        id: windowFactory
        Window {
            visible: true
            PasswordField {
                id: inner
                objectName: "inner"
            }
        }
    }

    function test_height_is_reserved_with_and_without_error() {
        var field = fieldFactory.createObject(null, {})
        verify(field !== null)
        var idle = field.height
        compare(idle, Theme.fieldHeight + 24)
        field.errorText = "Wrong password. Try again."
        compare(field.height, idle)
        verify(field.errorLineItem !== null)
        verify(field.errorLineItem.visible)
        field.destroy()
    }

    function test_error_line_hidden_when_empty() {
        var field = fieldFactory.createObject(null, {})
        verify(field !== null)
        verify(field.errorLineItem !== null)
        verify(!field.errorLineItem.visible)
        field.destroy()
    }

    function test_error_border_wins_over_focus() {
        var field = fieldFactory.createObject(null, {})
        verify(field !== null)
        compare(field.errorText, "")
        field.errorText = "Wrong password. Try again."
        verify(field.inputItem !== null)
        compare(field.inputItem.background.border.color, Theme.error)
        field.destroy()
    }

    function test_error_clears_field_and_takes_focus() {
        var window = windowFactory.createObject(null, {})
        verify(window !== null)
        var field = null
        for (var i = 0; i < window.contentItem.children.length; i++) {
            if (window.contentItem.children[i].objectName === "inner") {
                field = window.contentItem.children[i]
            }
        }
        verify(field !== null)
        var input = field.inputItem
        verify(input !== null)
        field.text = "secret"
        field.errorText = "Wrong password. Try again."
        compare(field.text, "")
        tryVerify(function() { return input.activeFocus }, 2000)
        window.destroy()
    }
}
