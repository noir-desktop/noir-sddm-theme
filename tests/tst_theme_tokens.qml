import QtQuick
import QtTest
import "../Components"
import "../Components/ui" as Ui

TestCase {
    name: "ThemeTokens"

    function hex(color) {
        return String(color).toUpperCase()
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
        compare(hex(Theme.background), hex(Ui.Theme.background))
        compare(hex(Theme.surface), hex(Ui.Theme.elevated))
        compare(hex(Theme.border), hex(Ui.Theme.border))
        compare(hex(Theme.primary), hex(Ui.Theme.primary))
        compare(hex(Theme.foreground), hex(Ui.Theme.foreground))
        compare(hex(Theme.mutedForeground), hex(Ui.Theme.mutedForeground))
        compare(hex(Theme.faintForeground), hex(Ui.Theme.faintForeground))
        compare(hex(Theme.error), hex(Ui.Theme.destructive))
    }
}
