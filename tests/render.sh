#!/usr/bin/env bash
# Render the theme in sddm-greeter-qt6 --test-mode and capture a screenshot.
# Usage: tests/render.sh <output.png>
#
# The greeter runs on the current Wayland session and is always killed by PID
# when the capture finishes or fails. Prints "rendered: <output.png>".
set -euo pipefail

out="${1:?usage: render.sh <output.png>}"
theme="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

sddm-greeter-qt6 --test-mode --theme "$theme" &
pid=$!

kill_pid() {
    kill "$pid" 2>/dev/null || true
}
trap kill_pid EXIT

if [ -n "${NIRI_SOCKET:-}" ] && command -v niri >/dev/null 2>&1; then
    for _ in $(seq 1 75); do
        if niri msg --json windows 2>/dev/null | grep -q "$pid"; then
            break
        fi
        sleep 0.2
    done
    sleep 1.5
    id="$(niri msg --json windows | python3 -c "import json,sys; print([w['id'] for w in json.load(sys.stdin) if w.get('pid') == $pid][0])")"
    niri msg action screenshot-window --id "$id" --path "$out"
else
    # No Niri session (for example under Umbriel): the test window opens on
    # the current session, so capture the outputs once it is up.
    sleep 3
    grim "$out"
fi

kill "$pid" 2>/dev/null || true
for _ in $(seq 1 50); do
    kill -0 "$pid" 2>/dev/null || break
    sleep 0.1
done
if kill -0 "$pid" 2>/dev/null; then
    echo "render.sh: greeter $pid is still alive" >&2
    exit 1
fi
trap - EXIT

echo "rendered: $out"
