import QtQuick
import QtTest
import "../Components"

TestCase {
    name: "ThemeTokens"

    function hex(item) {
        return item.toString().toUpperCase()
    }

    function test_palette_matches_terminal_noir() {
        compare(hex(Theme.background), "#0B0B0C")
        compare(hex(Theme.surface), "#18181B")
        compare(hex(Theme.border), "#222226")
        compare(hex(Theme.primary), "#F5A623")
        compare(hex(Theme.foreground), "#F4F4F5")
        compare(hex(Theme.mutedForeground), "#A1A1AA")
        compare(hex(Theme.faintForeground), "#6B6B74")
        compare(hex(Theme.error), "#FFB7B0")
    }

    function test_palette_comes_from_the_tokens() {
        compare(hex(Theme.background), hex(Tokens.dark.surface.base))
        compare(hex(Theme.surface), hex(Tokens.dark.surface.elevated))
        compare(hex(Theme.border), hex(Tokens.dark.surface.border))
        compare(hex(Theme.primary), hex(Tokens.dark.accent.primary))
        compare(hex(Theme.foreground), hex(Tokens.dark.text.primary))
        compare(hex(Theme.mutedForeground), hex(Tokens.dark.text.muted))
        compare(hex(Theme.faintForeground), hex(Tokens.dark.text.faint))
        compare(hex(Theme.error), hex(Tokens.dark.accent.error))
    }
}
