.pragma library

var weekdays = [
    "Sunday", "Monday", "Tuesday", "Wednesday",
    "Thursday", "Friday", "Saturday"
]

var months = [
    "January", "February", "March", "April", "May", "June",
    "July", "August", "September", "October", "November", "December"
]

function twoDigits(value) {
    return (value < 10 ? "0" : "") + value
}

function formatClock(date) {
    return twoDigits(date.getHours()) + ":" + twoDigits(date.getMinutes())
}

function formatDate(date) {
    return weekdays[date.getDay()] + ", " + months[date.getMonth()] + " " + date.getDate()
}
