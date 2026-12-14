import QtQuick
import QtTest
import "../Components/ui" as Ui

TestCase {
    name: "Icons"

    readonly property var names: [
        "arrow-right", "user", "power", "rotate-cw", "moon",
        "chevron-down", "circle-alert"
    ]

    Repeater {
        id: images
        model: names
        Ui.Icon {
            name: modelData
        }
    }

    function test_icons_load() {
        compare(images.count, 7)
        for (var i = 0; i < images.count; i++) {
            var icon = images.itemAt(i)
            tryCompare(icon, "imageStatus", Image.Ready, 2000)
        }
    }
}
