pragma Singleton
import QtQuick

Item {
    // Palette (Terminal Noir)
    readonly property color background: "#0B0B0C"
    readonly property color surface: "#18181B"
    readonly property color border: "#222226"
    readonly property color primary: "#F5A623"
    readonly property color foreground: "#F4F4F5"
    readonly property color mutedForeground: "#A1A1AA"
    readonly property color faintForeground: "#6B6B74"
    readonly property color error: "#FFB7B0"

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
