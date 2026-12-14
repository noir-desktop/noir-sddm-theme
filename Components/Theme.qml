pragma Singleton
import QtQuick

Item {
    // Palette (Terminal Noir, from the noir-ui Tokens singleton)
    readonly property color background: Tokens.dark.surface.base
    readonly property color surface: Tokens.dark.surface.elevated
    readonly property color border: Tokens.dark.surface.border
    readonly property color primary: Tokens.dark.accent.primary
    readonly property color foreground: Tokens.dark.text.primary
    readonly property color mutedForeground: Tokens.dark.text.muted
    readonly property color faintForeground: Tokens.dark.text.faint
    readonly property color error: Tokens.dark.accent.error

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
