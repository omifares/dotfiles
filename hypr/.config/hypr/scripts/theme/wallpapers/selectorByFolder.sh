#!/bin/bash
set -euo pipefail

script_dir=$(dirname -- "$0")
root="$HOME/Pictures/wallpapers"
if [[ ! -d "$root" ]]; then
    rofi -e "Wallpaper directory not found: $root"
    exit 1
fi

styles=()
labels=()
while IFS= read -r -d '' dir; do
    [[ "$dir" == *$'\n'* ]] && continue
    styles+=("$dir")
    labels+=("${dir##*/}")
done < <(find "$root" -mindepth 1 -maxdepth 1 -type d -print0 | sort -z)

if (( ${#styles[@]} == 0 )); then
    rofi -e "No wallpaper styles found in $root"
    exit 1
fi
if ! choice=$(printf '%s\n' "${labels[@]}" | rofi -dmenu -no-custom -format i -p "Select style"); then
    exit 0
fi
[[ "$choice" =~ ^(0|[1-9][0-9]*)$ ]] || exit 1
(( choice < ${#styles[@]} )) || exit 1

exec "$script_dir/selector.sh" "${styles[choice]}"
