.pragma library

function powerActions(caps) {
    var safe = (typeof caps === "object" && caps !== null) ? caps : {}
    return [
        { id: "poweroff", label: "Power off", icon: "power", enabled: safe.canPowerOff === true },
        { id: "reboot", label: "Restart", icon: "rotate-cw", enabled: safe.canReboot === true },
        { id: "suspend", label: "Suspend", icon: "moon", enabled: safe.canSuspend === true },
    ]
}
