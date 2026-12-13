.pragma library

var failedMessage = "Wrong password. Try again."

function initialState() {
    return { busy: false, error: "" }
}

function reduce(state, event) {
    if (event === "submit") {
        return { busy: true, error: "" }
    }
    if (event === "failed") {
        return { busy: false, error: failedMessage }
    }
    if (event === "succeeded") {
        return { busy: true, error: "" }
    }
    return { busy: state.busy, error: state.error }
}

function canAttempt(userName, password) {
    return typeof userName === "string" && userName.length > 0
        && typeof password === "string" && password.length > 0
}
