#!/bin/bash
# ============================================================================
# Graceful window close for Omarchy/Hyprland (macOS-style Cmd+Q)
# Sends SIGTERM to the active window's process so the app can save/quit
# cleanly. Falls back to SIGKILL if the app hasn't exited after WAIT_SECONDS.
# ============================================================================

WAIT_SECONDS="${WAIT_SECONDS:-5}"

pid=$(hyprctl activewindow -j | jq -r '.pid' 2>/dev/null)

if [[ -z "$pid" || "$pid" == "null" || "$pid" == "0" ]]; then
    exit 0
fi

kill -TERM "$pid" 2>/dev/null

for _ in $(seq 1 "$WAIT_SECONDS"); do
    if ! kill -0 "$pid" 2>/dev/null; then
        exit 0
    fi
    sleep 1
done

kill -KILL "$pid" 2>/dev/null