import QtQuick
import "clock.js" as ClockFormat

Column {
    id: root
    spacing: Theme.gapClockDate

    property date now: new Date()

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.now = new Date()
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: ClockFormat.formatClock(root.now)
        color: Theme.foreground
        font.family: Theme.fontFamily
        font.weight: 700
        font.pixelSize: Theme.clockSize
        font.letterSpacing: -2.24
        lineHeight: 1
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: ClockFormat.formatDate(root.now)
        color: Theme.foreground
        font.family: Theme.fontFamily
        font.weight: 500
        font.pixelSize: Theme.dateSize
    }
}
