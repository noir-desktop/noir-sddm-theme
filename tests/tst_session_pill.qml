import QtQuick
import QtQuick.Window
import QtTest
import "../Components"

TestCase {
    name: "SessionPill"

    ListModel {
        id: sessions
        ListElement { name: "niri" }
        ListElement { name: "umbriel" }
    }

    ListModel {
        id: empty
    }

    Component {
        id: stageFactory
        Window {
            visible: true
            width: 400
            height: 400
            property alias pill: pill
            SessionPill {
                id: pill
                objectName: "pill"
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 80
            }
        }
    }

    function makePill(model, index) {
        var win = stageFactory.createObject(null, {})
        verify(win !== null)
        win.pill.model = model
        win.pill.currentIndex = index === undefined ? 0 : index
        return win
    }

    function focusPill(win) {
        win.requestActivate()
        tryVerify(function() { return win.active }, 2000)
        win.pill.forceActiveFocus()
        tryVerify(function() { return win.pill.activeFocus }, 2000)
    }

    function test_label_shows_current_session() {
        var win = makePill(sessions, 1)
        compare(win.pill.count, 2)
        compare(win.pill.currentLabel, "umbriel")
        compare(win.pill.Accessible.name, "Session: umbriel")
        win.destroy()
    }

    function test_enter_opens_and_escape_closes_without_change() {
        var win = makePill(sessions, 0)
        focusPill(win)
        keyClick(Qt.Key_Enter)
        verify(win.pill.expanded)
        compare(win.pill.highlightIndex, 0)
        keyClick(Qt.Key_Escape)
        verify(!win.pill.expanded)
        compare(win.pill.currentIndex, 0)
        verify(win.pill.activeFocus)
        win.destroy()
    }

    function test_arrows_move_highlight_and_enter_picks() {
        var win = makePill(sessions, 0)
        focusPill(win)
        keyClick(Qt.Key_Enter)
        keyClick(Qt.Key_Down)
        compare(win.pill.highlightIndex, 1)
        compare(win.pill.currentIndex, 0)
        var row0 = win.pill.menuRepeater.itemAt(0)
        var row1 = win.pill.menuRepeater.itemAt(1)
        verify(Qt.colorEqual(row1.color, Theme.border))
        verify(!Qt.colorEqual(row0.color, Theme.border))
        keyClick(Qt.Key_Enter)
        compare(win.pill.currentIndex, 1)
        verify(!win.pill.expanded)
        compare(win.pill.currentLabel, "umbriel")
        win.destroy()
    }

    function test_down_wraps_without_changing_index() {
        var win = makePill(sessions, 1)
        focusPill(win)
        keyClick(Qt.Key_Enter)
        compare(win.pill.highlightIndex, 1)
        keyClick(Qt.Key_Down)
        compare(win.pill.highlightIndex, 0)
        compare(win.pill.currentIndex, 1)
        keyClick(Qt.Key_Escape)
        verify(!win.pill.expanded)
        compare(win.pill.currentIndex, 1)
        win.destroy()
    }

    function test_click_row_picks_and_closes() {
        var win = makePill(sessions, 0)
        focusPill(win)
        keyClick(Qt.Key_Enter)
        var row = win.pill.menuRepeater.itemAt(1)
        verify(row !== null)
        compare(row.objectName, "session-row-1")
        compare(row.Accessible.name, "umbriel")
        mouseClick(row, row.width / 2, row.height / 2)
        compare(win.pill.currentIndex, 1)
        verify(!win.pill.expanded)
        win.destroy()
    }

    function test_empty_model_shows_fallback_and_does_not_open() {
        var win = makePill(empty, -1)
        compare(win.pill.count, 0)
        compare(win.pill.currentLabel, "Session")
        focusPill(win)
        keyClick(Qt.Key_Enter)
        verify(!win.pill.expanded)
        win.destroy()
    }
}
