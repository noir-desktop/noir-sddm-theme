.pragma library

function animationsEnabled(raw) {
    if (raw === undefined || raw === null) {
        return true
    }
    if (typeof raw === "boolean") {
        return raw
    }
    if (typeof raw === "number") {
        return raw !== 0
    }
    if (typeof raw !== "string") {
        return true
    }
    var name = raw.replace(/^\s+|\s+$/g, "").toLowerCase()
    if (name.length === 0) {
        return true
    }
    return name !== "false" && name !== "0" && name !== "no" && name !== "off"
}

function enterDuration(enabled) {
    if (enabled === true) {
        return 300
    }
    return 0
}
