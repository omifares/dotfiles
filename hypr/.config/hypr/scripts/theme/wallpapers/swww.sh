#!/bin/bash
set -euo pipefail

warn() { printf 'Wallpaper: %s\n' "$*" >&2; }

# The caller must pass one concrete image, not a glob or a command string.
if [[ $# -ne 1 || ! -f "$1" || ! -r "$1" ]]; then
    warn "Expected one readable image path"
    exit 1
fi
wallpaper=$(realpath -- "$1")

# Serialize this script's Wallust runs so simultaneous selections do not clash.
: "${XDG_RUNTIME_DIR:?XDG_RUNTIME_DIR is required in the Wayland session}"
exec {lock_fd}>"$XDG_RUNTIME_DIR/hypr-wallust.lock"
if ! flock -n "$lock_fd"; then
    warn "Another wallpaper update is in progress"
    exit 1
fi

# Support both old swww init and newer standalone swww-daemon.
if ! swww query >/dev/null 2>&1; then
    if command -v swww-daemon >/dev/null 2>&1; then
        (exec {lock_fd}>&-; exec nohup swww-daemon </dev/null >/dev/null 2>&1) &
    else
        (exec {lock_fd}>&-; swww init)
    fi
    for ((i = 0; i < 30; i++)); do
        swww query >/dev/null 2>&1 && break
        sleep 0.1
    done
    if ! swww query >/dev/null 2>&1; then
        warn "swww daemon did not become ready"
        exit 1
    fi
fi

# Generate the existing templates once, then change the image.
wallust run "$wallpaper"
swww img "$wallpaper" --transition-fps 75 --transition-type any --transition-duration 1

# Apply only the Lua palette; a full reload would reset the desktop mode.
# Check the textual reply too: hyprctl can print an error without failing.
if ! reply=$(hyprctl eval 'assert(require("lua.features.wallust").refresh(), "Invalid Wallust palette")'); then
    warn "Lua palette refresh failed; fallback timer will retry"
elif [[ "$reply" != "ok" ]]; then
    warn "Lua palette refresh: $reply; fallback timer will retry"
fi

# Reload existing components in-place; do not kill or launch duplicates.
if pgrep -x -u "$UID" waybar >/dev/null; then
    pkill -USR2 -x -u "$UID" waybar || warn "Waybar reload failed"
fi
if pgrep -x -u "$UID" swaync >/dev/null; then
    swaync-client --reload-css --skip-wait || warn "SwayNC CSS reload failed"
fi
