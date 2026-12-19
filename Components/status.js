.pragma library

function statusLine(errorText, capsLock) {
    if (typeof errorText === "string" && errorText.length > 0) {
        return { kind: "error", text: errorText }
    }
    if (capsLock === true) {
        return { kind: "caps", text: "Caps Lock is on" }
    }
    return { kind: "none", text: "" }
}
