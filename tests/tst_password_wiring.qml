import QtQuick
import QtQuick.Window
import QtTest
import "../Components"

TestCase {
    name: "PasswordWiring"

    Component {
        id: fieldFactory
        PasswordField {
        }
    }

    Component {
        id: spyFactory
        SignalSpy {
            signalName: "accepted"
        }
    }

    function test_empty_does_not_emit() {
        var field = fieldFactory.createObject(null, {})
        verify(field !== null)
        var spy = createTemporaryObject(spyFactory, null, { "target": field })
        field.submit()
        compare(spy.count, 0)
        compare(field.text, "")
    }

    function test_text_emits_password() {
        var field = fieldFactory.createObject(null, {})
        verify(field !== null)
        var spy = createTemporaryObject(spyFactory, null, { "target": field })
        field.text = "secret"
        field.submit()
        compare(spy.count, 1)
        compare(spy.signalArguments[0][0], "secret")
    }

    function test_busy_does_not_emit() {
        var field = fieldFactory.createObject(null, {})
        verify(field !== null)
        var spy = createTemporaryObject(spyFactory, null, { "target": field })
        field.text = "secret"
        field.busy = true
        field.submit()
        compare(spy.count, 0)
    }

    Component {
        id: focusStageFactory
        Window {
            visible: true
            width: 400
            height: 200
            property alias field: field
            PasswordField {
                id: field
                anchors.centerIn: parent
            }
        }
    }

    function test_focus_field_requests_focus() {
        var win = focusStageFactory.createObject(null, {})
        verify(win !== null)
        win.requestActivate()
        tryVerify(function() { return win.active }, 2000)
        win.field.focusField()
        tryVerify(function() { return win.field.inputItem.activeFocus }, 2000)
        win.destroy()
    }
}
