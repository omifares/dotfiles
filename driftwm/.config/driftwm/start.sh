#!/usr/bin/env bash
set -euo pipefail
dir="${XDG_CONFIG_HOME:-$HOME/.config}/driftwm"
: "${XDG_RUNTIME_DIR:?Wayland runtime directory not set}"
: "${WAYLAND_DISPLAY:?Wayland display not set}"
runtime="$XDG_RUNTIME_DIR/bellatrix-driftwm-$WAYLAND_DISPLAY"
mkdir -p -m 700 -- "$runtime"

# Same Clipse history and notification theme as Hyprland. Avoid starting a
# second listener or SwayNC instance in a nested session.
if [[ -z ${BELLATRIX_NESTED:-} ]]; then
    if command -v clipse >/dev/null; then
        clipse -listen || echo "Clipse listener failed" >&2
    fi
    if command -v swaync >/dev/null && ! pgrep -u "$UID" -x swaync >/dev/null; then
        swaync &
    fi
fi

# Rebuild from Wallust with an opaque, compositor-specific theme.
bash "$dir/bar-theme.sh"

bash "$dir/wallpaper.sh" restore &
# Watch generated CSS and restart only the Waybar child of this session.
exec python3 "$dir/bar-run.py"
