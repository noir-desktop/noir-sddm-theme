import QtQuick
import QtTest
import "../Components/wallpaper.js" as Wallpaper

TestCase {
    name: "Wallpaper"

    function test_parse_list() {
        compare(Wallpaper.parseList("a.png, b.png ,,c.png"), ["a.png", "b.png", "c.png"])
    }

    function test_parse_empty() {
        compare(Wallpaper.parseList(""), [])
        compare(Wallpaper.parseList(undefined), [])
        compare(Wallpaper.parseList(null), [])
    }

    function test_random_bounds() {
        var list = ["a.png", "b.png", "c.png"]
        compare(Wallpaper.pickWallpaper(list, "random", 0), "a.png")
        compare(Wallpaper.pickWallpaper(list, "random", 0.999), "c.png")
        compare(Wallpaper.pickWallpaper(list, "random", 1), "c.png")
    }

    function test_random_clamps_bad_seed() {
        var list = ["a.png", "b.png", "c.png"]
        compare(Wallpaper.pickWallpaper(list, "random", -0.5), "a.png")
        compare(Wallpaper.pickWallpaper(list, "random", 2), "a.png")
        compare(Wallpaper.pickWallpaper(list, "random", NaN), "a.png")
    }

    function test_random_empty_list() {
        compare(Wallpaper.pickWallpaper([], "random", 0.5), "")
    }

    function test_named_wallpaper() {
        var list = ["a.png", "b.png", "c.png"]
        compare(Wallpaper.pickWallpaper(list, "b.png", 0.9), "b.png")
    }

    function test_unsafe_names_rejected() {
        var list = ["a.png", "b.png", "c.png"]
        compare(Wallpaper.pickWallpaper(list, "../x.png", 0.5), "")
        compare(Wallpaper.pickWallpaper(list, "a/b.png", 0.5), "")
    }

    function test_empty_request_means_random() {
        var list = ["a.png", "b.png", "c.png"]
        compare(Wallpaper.pickWallpaper(list, "", 0.5), "b.png")
    }
}
