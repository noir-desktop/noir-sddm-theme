import QtQuick

// Non-visual entry fade: moves target opacity from 0 to 1 once, unless
// animations are off (enabled false or duration 0), in which case the
// target stays fully visible and no animation runs.
QtObject {
    id: root

    property Item target: null
    property bool enabled: true
    property int duration: 300
    property alias running: fadeAnim.running

    property NumberAnimation fade: NumberAnimation {
        id: fadeAnim
        target: root.target
        property: "opacity"
        from: 0
        to: 1
        duration: root.duration
        easing.type: Easing.BezierSpline
        easing.bezierCurve: [0.16, 1, 0.3, 1, 1, 1]
    }

    Component.onCompleted: {
        if (root.target === null || root.target === undefined) {
            return
        }
        if (root.enabled && root.duration > 0) {
            root.target.opacity = 0
            fade.start()
        } else {
            root.target.opacity = 1
        }
    }
}
