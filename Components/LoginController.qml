import QtQuick
import "login.js" as Login

Item {
    id: root
    visible: false

    // qmllint disable unqualified
    property var backend: sddm
    property string userName: ""
    property int sessionIndex: 0
    property bool busy: false
    property string errorText: ""

    signal succeeded()

    function attempt(password) {
        if (!Login.canAttempt(root.userName, password)) {
            return
        }
        var next = Login.reduce({ busy: root.busy, error: root.errorText }, "submit")
        root.busy = next.busy
        root.errorText = next.error
        root.backend.login(root.userName, password, root.sessionIndex)
    }

    Connections {
        target: root.backend
        function onLoginFailed() {
            var next = Login.reduce({ busy: root.busy, error: root.errorText }, "failed")
            root.busy = next.busy
            root.errorText = next.error
        }
        function onLoginSucceeded() {
            var next = Login.reduce({ busy: root.busy, error: root.errorText }, "succeeded")
            root.busy = next.busy
            root.errorText = next.error
            root.succeeded()
        }
    }
}
