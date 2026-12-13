import QtQuick
import QtTest

TestCase {
    name: "Icons"

    readonly property var names: [
        "arrow-right", "user", "power", "rotate-cw", "moon",
        "chevron-down", "circle-alert"
    ]

    Repeater {
        id: images
        model: names
        Image {
            source: "../Assets/icons/" + modelData + ".svg"
        }
    }

    function test_icons_load() {
        compare(images.count, 7)
        for (var i = 0; i < images.count; i++) {
            var img = images.itemAt(i)
            verify(img.status === Image.Ready, names[i] + " status=" + img.status)
            verify(img.sourceSize.width > 0 && img.sourceSize.height > 0,
                names[i] + " has no size")
        }
    }
}
