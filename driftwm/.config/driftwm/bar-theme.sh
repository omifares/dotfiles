#!/usr/bin/env bash
set -euo pipefail
dir="${XDG_CONFIG_HOME:-$HOME/.config}/driftwm"
shared="$HOME/.config/waybar/wallust/colors-waybar.css"
: "${XDG_RUNTIME_DIR:?Wayland runtime directory not set}"
: "${WAYLAND_DISPLAY:?Wayland display not set}"
runtime="$XDG_RUNTIME_DIR/bellatrix-driftwm-$WAYLAND_DISPLAY"
mkdir -p -m 700 -- "$runtime"
tmp=$(mktemp "$runtime/.bar.XXXXXXXX")
trap 'rm -f -- "$tmp"' EXIT
if [[ -r $shared ]] && grep -q '@define-color wallust_opaque_background ' "$shared" &&
   grep -q '@define-color foreground ' "$shared"; then
    # Strip Hyprland-only session override; DriftWM always stays opaque.
    sed '/^[[:space:]]*@import[[:space:]].*desktop-mode\.css/d' "$shared" > "$tmp"
    cat >> "$tmp" <<'COLORS'
@define-color driftbar_bg @wallust_opaque_background;
@define-color driftbar_fg @foreground;
COLORS
else
    cat > "$tmp" <<'COLORS'
@define-color driftbar_bg #101725;
@define-color driftbar_fg #e0ebff;
COLORS
fi
cat "$dir/bar.css" >> "$tmp"
mv -T -- "$tmp" "$runtime/bar.css"
# bar-run.py watches the atomic replacement; no SIGUSR2 reload needed.
