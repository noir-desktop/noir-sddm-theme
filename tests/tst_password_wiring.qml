import QtQuick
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
}
