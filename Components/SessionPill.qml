import QtQuick
import "sessions.js" as SessionLogic
import "ui" as Ui

Item {
    id: root
    height: 44
    width: Math.max(140, 16 + labelMetrics.width + 8 + 16 + 16)
    activeFocusOnTab: true

    // qmllint disable unqualified
    property var model: sessionModel
    property int currentIndex: -1
    property bool expanded: false
    property int highlightIndex: 0

    readonly property int count: rows.count
    readonly property string currentLabel: {
        if (root.count === 0) {
            return "Session"
        }
        var at = SessionLogic.clampIndex(root.currentIndex, root.count)
        if (at < 0) {
            return "Session"
        }
        var item = rows.itemAt(at)
        if (item === null || item === undefined) {
            return "Session"
        }
        // qmllint disable missing-property
        return SessionLogic.sessionLabel(item.entryName)
    }
    readonly property alias menuRepeater: menuRows
    readonly property bool hovered: pillMouse.containsMouse
    readonly property bool active: root.expanded || pillMouse.pressed

    Accessible.role: Accessible.Button
    Accessible.name: "Session: " + root.currentLabel

    function open() {
        if (root.count === 0) {
            return
        }
        root.highlightIndex = SessionLogic.clampIndex(root.currentIndex, root.count)
        root.expanded = true
    }

    function close(returnFocus) {
        root.expanded = false
        if (returnFocus) {
            root.forceActiveFocus()
        }
    }

    function toggle() {
        if (root.expanded) {
            root.close(false)
        } else {
            root.open()
        }
    }

    function moveHighlight(delta) {
        root.highlightIndex = SessionLogic.stepIndex(root.highlightIndex, root.count, delta)
    }

    function chooseHighlighted() {
        root.currentIndex = root.highlightIndex
        root.close(true)
    }

    onActiveFocusChanged: {
        if (!root.activeFocus && root.expanded) {
            root.close(false)
        }
    }

    Keys.onPressed: (event) => {
        if (!root.expanded) {
            if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter
                    || event.key === Qt.Key_Space || event.key === Qt.Key_Down) {
                root.open()
                event.accepted = true
            }
            return
        }
        if (event.key === Qt.Key_Down) {
            root.moveHighlight(1)
            event.accepted = true
        } else if (event.key === Qt.Key_Up) {
            root.moveHighlight(-1)
            event.accepted = true
        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter
                || event.key === Qt.Key_Space) {
            root.chooseHighlighted()
            event.accepted = true
        } else if (event.key === Qt.Key_Escape) {
            root.close(true)
            event.accepted = true
        }
    }

    TextMetrics {
        id: labelMetrics
        font.family: Theme.fontFamily
        font.weight: 500
        font.pixelSize: Theme.labelSize
        text: root.currentLabel
    }

    Repeater {
        id: rows
        model: root.model
        delegate: Item {
            visible: false
            readonly property string entryName: model.name
        }
    }

    Rectangle {
        id: pill
        anchors.fill: parent
        radius: height / 2
        color: root.active || root.hovered ? Theme.border : Theme.surface
        border.width: 1
        border.color: Theme.border

        Row {
            anchors.centerIn: parent
            spacing: 8

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.currentLabel
                color: Theme.foreground
                font.family: Theme.fontFamily
                font.weight: 500
                font.pixelSize: Theme.labelSize
            }

            Ui.Icon {
                anchors.verticalCenter: parent.verticalCenter
                width: 16
                height: 16
                name: "chevron-down"
                tint: Theme.mutedForeground
                rotation: root.expanded ? 180 : 0
            }
        }

        MouseArea {
            id: pillMouse
            anchors.fill: parent
            hoverEnabled: true
            onClicked: root.toggle()
        }
    }

    Rectangle {
        id: focusRing
        anchors.fill: parent
        radius: height / 2
        color: "transparent"
        border.width: 2
        border.color: Theme.foreground
        visible: root.activeFocus
    }

    Rectangle {
        id: menu
        anchors.bottom: pill.top
        anchors.bottomMargin: 8
        anchors.left: pill.left
        anchors.right: pill.right
        height: menuColumn.implicitHeight + 8
        visible: root.expanded
        color: Theme.surface
        border.width: 1
        border.color: Theme.border
        radius: Theme.radiusCard

        Column {
            id: menuColumn
            anchors.fill: parent
            anchors.margins: 4

            Repeater {
                id: menuRows
                model: root.model
                delegate: Rectangle {
                    objectName: "session-row-" + index
                    width: menuColumn.width - 8
                    height: 44
                    radius: 8
                    color: (rowMouse.containsMouse || index === root.highlightIndex) ? Theme.border : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: SessionLogic.sessionLabel(model.name)
                        color: index === root.currentIndex ? Theme.foreground : Theme.mutedForeground
                        font.family: Theme.fontFamily
                        font.weight: index === root.currentIndex ? 600 : 500
                        font.pixelSize: Theme.labelSize
                    }

                    Accessible.role: Accessible.MenuItem
                    Accessible.name: SessionLogic.sessionLabel(model.name)

                    MouseArea {
                        id: rowMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: {
                            root.currentIndex = index
                            root.close(true)
                        }
                    }
                }
            }
        }
    }
}
