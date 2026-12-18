#!/bin/bash
set -euo pipefail

script_dir=$(dirname -- "$0")
root="$HOME/Pictures/wallpapers"
if [[ ${1:-} = /* ]]; then
    dir=$1
else
    dir="$root/${1:-}"
fi
if [[ ! -d "$dir" ]]; then
    printf 'Wallpaper directory not found: %s\n' "$dir" >&2
    exit 1
fi

# NUL-separated paths are safe even with spaces, quotes and glob characters.
mapfile -d '' -t pics < <(find "$dir" -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.gif' -o -iname '*.webp' \) -print0)
if (( ${#pics[@]} == 0 )); then
    printf 'No wallpapers found in %s\n' "$dir" >&2
    exit 1
fi

exec "$script_dir/swww.sh" "${pics[RANDOM % ${#pics[@]}]}"
