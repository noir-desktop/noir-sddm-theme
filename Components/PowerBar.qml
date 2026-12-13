import QtQuick
import "power.js" as Power

Row {
    id: root
    spacing: 12

    // qmllint disable unqualified
    property var backend: sddm

    readonly property var actions: Power.powerActions(root.backend)
    readonly property alias buttonRepeater: buttons

    property Item firstButton: null
    property Item lastButton: null
    property Item nextTabItem: null
    property Item prevTabItem: null

    function trigger(id) {
        if (id === "poweroff") {
            root.backend.powerOff()
        } else if (id === "reboot") {
            root.backend.reboot()
        } else if (id === "suspend") {
            root.backend.suspend()
        }
    }

    Component.onCompleted: {
        firstButton = buttons.itemAt(0)
        lastButton = buttons.itemAt(buttons.count - 1)
    }

    Repeater {
        id: buttons
        model: root.actions
        delegate: PowerButton {
            objectName: "power-" + modelData.id
            iconName: modelData.icon
            label: modelData.label
            enabled: modelData.enabled
            KeyNavigation.tab: index === buttons.count - 1 ? root.nextTabItem : null
            KeyNavigation.backtab: index === 0 ? root.prevTabItem : null
            onClicked: {
                if (modelData.enabled) {
                    root.trigger(modelData.id)
                }
            }
        }
    }
}
