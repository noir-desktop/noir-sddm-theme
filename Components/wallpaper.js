.pragma library

function parseList(raw) {
    if (typeof raw !== "string" || raw.length === 0) {
        return []
    }
    var out = []
    var parts = raw.split(",")
    for (var i = 0; i < parts.length; i++) {
        var name = parts[i].replace(/^\s+|\s+$/g, "")
        if (name.length > 0) {
            out.push(name)
        }
    }
    return out
}

function isSafeName(name) {
    return typeof name === "string"
        && name.length > 0
        && name !== "."
        && name.indexOf("/") === -1
        && name.indexOf("\\") === -1
        && name !== ".."
}

function clampSeed(rnd) {
    if (typeof rnd !== "number" || isNaN(rnd) || rnd < 0 || rnd > 1) {
        return 0
    }
    return rnd
}

function pickWallpaper(list, requested, rnd) {
    if (!list || list.length === 0) {
        if (requested === "random" || !requested) {
            return ""
        }
        return isSafeName(requested) ? requested : ""
    }
    if (requested === "random" || !requested) {
        var seed = clampSeed(rnd)
        var index = Math.min(Math.floor(seed * list.length), list.length - 1)
        return list[index]
    }
    return isSafeName(requested) ? requested : ""
}
