.pragma library

var accountsServicePrefix = "file:///var/lib/AccountsService/icons/"

function isSafeName(name) {
    return typeof name === "string"
        && name.length > 0
        && name.indexOf("/") === -1
        && name.indexOf("\\") === -1
        && name !== "."
        && name !== ".."
}

function asUrl(icon) {
    if (!icon) {
        return ""
    }
    if (icon.indexOf("://") !== -1) {
        return icon
    }
    if (icon.charAt(0) === "/") {
        return "file://" + icon
    }
    return icon
}

function avatarCandidates(icon, name) {
    var candidates = []
    var url = asUrl(icon)
    if (url) {
        candidates.push(url)
    }
    if (isSafeName(name)) {
        candidates.push(accountsServicePrefix + name)
    }
    if (candidates.length === 0) {
        return [""]
    }
    candidates.push("")
    return candidates
}

function displayName(realName, name) {
    if (realName) {
        return realName
    }
    return name || ""
}
