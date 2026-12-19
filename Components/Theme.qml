pragma Singleton
import QtQuick
import "animations.js" as AnimLogic
import "ui" as Ui

Item {
    // Set from theme.conf by a Binding in Main.qml; false turns every
    // theme animation off. Defaults to true (fail open).
    property bool animations: true
    property int enterDuration: AnimLogic.enterDuration(animations)

    // Palette (Terminal Noir, from the noir-ui Theme singleton)
    readonly property color background: Ui.Theme.background
    readonly property color surface: Ui.Theme.elevated
    readonly property color border: Ui.Theme.border
    readonly property color primary: Ui.Theme.primary
    readonly property color foreground: Ui.Theme.foreground
    readonly property color mutedForeground: Ui.Theme.mutedForeground
    readonly property color faintForeground: Ui.Theme.faintForeground
    readonly property color error: Ui.Theme.destructive
    readonly property color warning: Ui.Theme.warning

    // Typography
    readonly property string fontFamily: "Inter"
    readonly property int clockSize: 112
    readonly property int dateSize: 18
    readonly property int nameSize: 18
    readonly property int fieldSize: 14
    readonly property int labelSize: 12

    // Shapes and spacing
    readonly property int radiusFull: 9999
    readonly property int radiusCard: 12
    readonly property int edge: 32
    readonly property int gapClockDate: 18
    readonly property int gap: 26
    readonly property int gapAboveAvatar: 34

    // Blocks
    readonly property int avatarSize: 160
    readonly property int fieldWidth: 360
    readonly property int fieldHeight: 44

    FontLoader {
        id: interRegular
        source: "../Fonts/Inter-Regular.ttf"
    }

    FontLoader {
        id: interMedium
        source: "../Fonts/Inter-Medium.ttf"
    }

    FontLoader {
        id: interSemiBold
        source: "../Fonts/Inter-SemiBold.ttf"
    }

    FontLoader {
        id: interBold
        source: "../Fonts/Inter-Bold.ttf"
    }
}
