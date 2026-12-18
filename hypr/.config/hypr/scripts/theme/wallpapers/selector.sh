#!/bin/bash
set -euo pipefail

script_dir=$(dirname -- "$0")
dir=${1:-"$HOME/Pictures/wallpapers"}
if [[ ! -d "$dir" ]]; then
    rofi -e "Wallpaper directory not found: $dir"
    exit 1
fi
dir=$(realpath -- "$dir")

# Map a Rofi row directly to its path, never rebuild a wildcard from a label.
# Newlines cannot be represented as a single row in a dmenu menu.
pics=()
labels=("Random")
while IFS= read -r -d '' file; do
    [[ "$file" == *$'\n'* ]] && continue
    pics+=("$file")
    labels+=("${file#"$dir/"}")
done < <(find "$dir" -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.gif' -o -iname '*.webp' \) -print0 | sort -z)

if (( ${#pics[@]} == 0 )); then
    rofi -e "No wallpapers found in $dir"
    exit 1
fi
if ! choice=$(printf '%s\n' "${labels[@]}" | rofi -dmenu -no-custom -format i -p "Select wallpaper"); then
    exit 0
fi
[[ "$choice" =~ ^(0|[1-9][0-9]*)$ ]] || exit 1
(( choice < ${#labels[@]} )) || exit 1
if (( choice == 0 )); then
    exec "$script_dir/random.sh" "$dir"
fi
exec "$script_dir/swww.sh" "${pics[choice-1]}"
