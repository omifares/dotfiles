#!/bin/bash
set -euo pipefail
base="$HOME/.config/hypr"
state="$base/lua-theme"
current=classic
if [[ -r "$state" ]]; then
    read -r current < "$state" || current=classic
fi
case "$current" in classic|cyber) ;; *) current=classic ;; esac
if [[ "$current" == classic ]]; then
    choice=$(printf '%s\n' classic cyber | rofi -dmenu -p 'Select your hypr config' -selected-row 0) || exit 0
else
    choice=$(printf '%s\n' classic cyber | rofi -dmenu -p 'Select your hypr config' -selected-row 1) || exit 0
fi
case "$choice" in classic|cyber) ;; *) exit 0 ;; esac
[[ "$choice" != "$current" ]] || exit 0
# Atomic update of this migration's own marker, not of hyprland.conf.
tmp=$(mktemp "$base/.lua-theme.XXXXXXXX")
trap 'rm -f -- "$tmp"' EXIT
printf '%s\n' "$choice" > "$tmp"
mv -T -- "$tmp" "$state"
hyprctl reload
hyprctl configerrors
