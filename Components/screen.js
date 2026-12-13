.pragma library

function isPrimaryScreen(screenName, primaryName) {
    if (!screenName || !primaryName) {
        return false
    }
    return screenName === primaryName
}
