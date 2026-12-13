import QtQuick
import "power.js" as Power

Row {
    id: root
    spacing: 12

    // qmllint disable unqualified
    property var backend: sddm

    readonly property var actions: Power.powerActions(root.backend)
    readonly property alias buttonRepeater: buttons
    readonly property int firstEnabledIndex: {
        for (let i = 0; i < root.actions.length; i++) {
            if (root.actions[i].enabled) {
                return i
            }
        }
        return -1
    }
    readonly property int lastEnabledIndex: {
        for (let i = root.actions.length - 1; i >= 0; i--) {
            if (root.actions[i].enabled) {
                return i
            }
        }
        return -1
    }

    property Item firstButton: null
    property Item lastButton: null
    property Item nextTabItem: null
    property Item prevTabItem: null

    function updateEdgeButtons() {
        firstButton = firstEnabledIndex >= 0 ? buttons.itemAt(firstEnabledIndex) : null
        lastButton = lastEnabledIndex >= 0 ? buttons.itemAt(lastEnabledIndex) : null
    }

    function trigger(id) {
        if (id === "poweroff") {
            root.backend.powerOff()
        } else if (id === "reboot") {
            root.backend.reboot()
        } else if (id === "suspend") {
            root.backend.suspend()
        }
    }

    Component.onCompleted: updateEdgeButtons()
    onActionsChanged: updateEdgeButtons()

    Repeater {
        id: buttons
        model: root.actions
        onItemAdded: root.updateEdgeButtons()
        onItemRemoved: root.updateEdgeButtons()
        delegate: PowerButton {
            objectName: "power-" + modelData.id
            iconName: modelData.icon
            label: modelData.label
            enabled: modelData.enabled
            KeyNavigation.tab: index === root.lastEnabledIndex ? root.nextTabItem : null
            KeyNavigation.backtab: index === root.firstEnabledIndex ? root.prevTabItem : null
            onClicked: {
                if (modelData.enabled) {
                    root.trigger(modelData.id)
                }
            }
        }
    }
}
