.pragma library

function validCount(count) {
    return typeof count === "number" && isFinite(count)
        && Math.floor(count) === count && count > 0
}

function clampIndex(i, count) {
    if (!validCount(count)) {
        return -1
    }
    if (typeof i === "number" && isFinite(i)
        && Math.floor(i) === i && i >= 0 && i < count) {
        return i
    }
    return 0
}

function stepIndex(i, count, delta) {
    if (!validCount(count)) {
        return -1
    }
    var at = clampIndex(i, count)
    var moved = (at + delta) % count
    if (moved < 0) {
        moved += count
    }
    return moved
}

function sessionLabel(name) {
    if (typeof name !== "string") {
        return "Session"
    }
    var trimmed = name.replace(/^\s+|\s+$/g, "")
    if (trimmed === "") {
        return "Session"
    }
    return trimmed
}
