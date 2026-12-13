import QtQuick

Rectangle {
    id: root
    color: "#0B0B0C"

    FontLoader {
        id: interRegular
        source: "Fonts/Inter-Regular.ttf"
    }

    FontLoader {
        id: interMedium
        source: "Fonts/Inter-Medium.ttf"
    }

    FontLoader {
        id: interSemiBold
        source: "Fonts/Inter-SemiBold.ttf"
    }

    FontLoader {
        id: interBold
        source: "Fonts/Inter-Bold.ttf"
    }

    Text {
        anchors.centerIn: parent
        text: "Noir"
        color: "#F4F4F5"
        font.family: "Inter"
        font.weight: 700
        font.pixelSize: 48
    }
}
