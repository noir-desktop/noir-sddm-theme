import QtQuick
import QtTest
import "../Components"

TestCase {
    name: "LoginWiring"

    QtObject {
        id: fake
        signal loginFailed()
        signal loginSucceeded()
        property int callCount: 0
        property string lastUser: ""
        property string lastPassword: ""
        property int lastIndex: -1
        function login(user, password, index) {
            callCount += 1
            lastUser = user
            lastPassword = password
            lastIndex = index
        }
    }

    Component {
        id: controllerFactory
        LoginController {
        }
    }

    function makeController(userName) {
        var controller = controllerFactory.createObject(null, {
            "backend": fake,
            "userName": userName === undefined ? "nando" : userName,
            "sessionIndex": 2
        })
        verify(controller !== null)
        return controller
    }

    function resetFake() {
        fake.callCount = 0
        fake.lastUser = ""
        fake.lastPassword = ""
        fake.lastIndex = -1
    }

    function test_attempt_calls_login_and_marks_busy() {
        resetFake()
        var controller = makeController()
        controller.attempt("secret")
        compare(fake.callCount, 1)
        compare(fake.lastUser, "nando")
        compare(fake.lastPassword, "secret")
        compare(fake.lastIndex, 2)
        compare(controller.busy, true)
        compare(controller.errorText, "")
        controller.destroy()
    }

    function test_attempt_with_empty_password_does_not_call_login() {
        resetFake()
        var controller = makeController()
        controller.attempt("")
        compare(fake.callCount, 0)
        compare(controller.busy, false)
        controller.destroy()
    }

    function test_attempt_with_empty_user_does_not_call_login() {
        resetFake()
        var controller = makeController("")
        controller.attempt("secret")
        compare(fake.callCount, 0)
        compare(controller.busy, false)
        controller.destroy()
    }

    function test_login_failed_releases_and_shows_error() {
        resetFake()
        var controller = makeController()
        controller.attempt("secret")
        fake.loginFailed()
        compare(controller.busy, false)
        compare(controller.errorText, "Wrong password. Try again.")
        controller.destroy()
    }

    function test_login_succeeded_keeps_busy() {
        resetFake()
        var controller = makeController()
        controller.attempt("secret")
        var spy = createTemporaryObject(spyFactory, null, { "target": controller })
        fake.loginSucceeded()
        compare(controller.busy, true)
        compare(controller.errorText, "")
        compare(spy.count, 1)
        controller.destroy()
    }

    Component {
        id: spyFactory
        SignalSpy {
            signalName: "succeeded"
        }
    }

    function test_second_attempt_clears_error() {
        resetFake()
        var controller = makeController()
        controller.attempt("wrong")
        fake.loginFailed()
        compare(controller.errorText, "Wrong password. Try again.")
        controller.attempt("secret")
        compare(controller.errorText, "")
        compare(controller.busy, true)
        compare(fake.callCount, 2)
        controller.destroy()
    }
}
