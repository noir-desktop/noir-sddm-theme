.pragma library

function canSubmit(text, busy) {
    if (busy) {
        return false
    }
    return typeof text === "string" && text.length > 0
}
