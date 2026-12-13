import QtQuick
import QtTest
import "../Components"

TestCase {
    name: "SessionLogin"

    ListModel {
        id: sessions
        ListElement { name: "niri" }
        ListElement { name: "umbriel" }
    }

    QtObject {
        id: fake
        signal loginFailed()
        signal loginSucceeded()
        property int lastIndex: -1
        property string lastUser: ""
        function login(user, password, index) {
            lastUser = user
            lastIndex = index
        }
    }

    Component {
        id: harnessFactory
        Item {
            property alias pill: pill
            property alias controller: controller
            SessionPill {
                id: pill
                model: sessions
                currentIndex: 0
            }
            LoginController {
                id: controller
                backend: fake
                userName: "nando"
                sessionIndex: pill.currentIndex
            }
        }
    }

    function test_pill_index_reaches_login() {
        var harness = harnessFactory.createObject(null, {})
        verify(harness !== null)
        harness.pill.currentIndex = 1
        harness.controller.attempt("x")
        compare(fake.lastUser, "nando")
        compare(fake.lastIndex, 1)
        harness.destroy()
    }

    function test_first_session_reaches_login() {
        var harness = harnessFactory.createObject(null, {})
        verify(harness !== null)
        harness.controller.attempt("x")
        compare(fake.lastIndex, 0)
        harness.destroy()
    }
}
