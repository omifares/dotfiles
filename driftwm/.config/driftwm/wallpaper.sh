#!/usr/bin/env bash
set -euo pipefail
dir="${XDG_CONFIG_HOME:-$HOME/.config}/driftwm"
: "${XDG_RUNTIME_DIR:?Wayland runtime directory not set}"
# Only write to a deliberately managed PNG, never overwrite the user's source.
tile="$HOME/.local/state/bellatrix-driftwm/tile.png"
mapfile -t bg < <(python3 - "$dir/config.toml" <<'PYMODE'
import os, sys, tomllib
with open(sys.argv[1], "rb") as f:
    bg = tomllib.load(f).get("background", {})
print(bg.get("type", "default"))
print(os.path.abspath(os.path.expanduser(bg.get("path", ""))))
PYMODE
)
background="${bg[0]:-default}"
if [[ $background == tile && ${bg[1]:-} != "$tile" ]]; then
    if [[ ${1:-select} != restore ]]; then
        printf 'Set [background].path to %s to enable tile selection.\n' "$tile" >&2
    fi
    exit 0
elif [[ $background != none && $background != tile ]]; then
    if [[ ${1:-select} != restore ]]; then
        printf 'Native wallpaper mode (%s): edit [background] in config.toml.\n' "$background" >&2
    fi
    exit 0
fi
# Share the lock with Hyprland's Wallust script.
exec {lock_fd}>"$XDG_RUNTIME_DIR/hypr-wallust.lock"
flock -n "$lock_fd" || exit 0
root="${WALLPAPER_DIR:-$HOME/Pictures/wallpapers}"
state="${XDG_STATE_HOME:-$HOME/.local/state}/bellatrix-driftwm/wallpaper"
if [[ $background == tile ]]; then
    state="$(dirname "$tile")/tile-source"
    # If first selected after using swww, use the previously selected image.
    previous="${XDG_STATE_HOME:-$HOME/.local/state}/bellatrix-driftwm/wallpaper"
    if [[ ${1:-select} == restore && ! -r $state && -r $previous ]]; then
        IFS= read -r image < "$previous" || true
        if [[ -f ${image:-} ]]; then
            mkdir -p -- "$(dirname "$state")"
            printf '%s\n' "$image" > "$state"
        fi
    fi
fi
mode=${1:-select}
if [[ $mode == restore && -r $state ]]; then
  IFS= read -r image < "$state" || true
  [[ -f ${image:-} ]] || mode=random
elif [[ $mode == restore ]]; then mode=random; fi
if [[ $mode != restore ]]; then
  [[ -d $root ]] || exit 0
  mapfile -d '' -t found < <(find "$root" -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) -print0 | sort -z)
  files=()
  for f in "${found[@]}"; do
    [[ $f == *$'\n'* ]] || files+=("$f")
  done
  (("${#files[@]}" > 0)) || exit 0
  if [[ $mode == random ]]; then
    image=${files[RANDOM % ${#files[@]}]}
  else
    labels=(); pics=()
    for f in "${files[@]}"; do
      [[ $f == *$'\n'* ]] && continue
      labels+=("${f#"$root"/}"); pics+=("$f")
    done
    choice=$(printf '%s\n' "${labels[@]}" | rofi -dmenu -format i -no-custom -p Wallpaper) || exit 0
    [[ $choice =~ ^(0|[1-9][0-9]*)$ ]] && ((choice < ${#pics[@]})) || exit 1
    image=${pics[choice]}
  fi
fi
changed=false
if [[ $background == tile ]]; then
    mkdir -p -- "$(dirname "$tile")"
    # The fixed .png extension matters: DriftWM 0.19 uses image::open.
    # Convert in-place in state directory, then atomically replace the tile.
    if [[ $mode != restore || ! -s $tile ]]; then
        tmp=$(mktemp --suffix=.png "$(dirname "$tile")/.tile.XXXXXXXX")
        trap 'rm -f -- "${tmp:-}"' EXIT
        if command -v ffmpeg >/dev/null; then
            ffmpeg -nostdin -hide_banner -loglevel error -y -i "$image" \
                -map 0:v:0 -frames:v 1 -c:v png -threads 1 -update 1 "$tmp"
        elif command -v magick >/dev/null; then
            magick "$image" -delete '1--1' "$tmp"
        elif command -v convert >/dev/null; then
            convert "$image" -delete '1--1' "$tmp"
        else
            echo "Install ffmpeg or ImageMagick to select an infinite image." >&2
            exit 1
        fi
        [[ -s $tmp ]] || exit 1
        mv -T -- "$tmp" "$tile"
        changed=true
    fi
    # v0.19 reload-config clears cached_bg and tile caches.
    driftwm msg action reload-config
else
    # swww sockets are per Wayland display. Never call Hyprland's scripts or kill its daemons.
    command -v swww >/dev/null || { echo "swww is required for external wallpaper mode" >&2; exit 1; }
    if ! swww query >/dev/null 2>&1; then
      if command -v swww-daemon >/dev/null; then (exec {lock_fd}>&-; exec swww-daemon) >/dev/null 2>&1 & else (exec {lock_fd}>&-; swww init); fi
      for i in {1..50}; do swww query >/dev/null 2>&1 && break; sleep .1; done
    fi
    swww img "$image" --transition-type any --transition-duration 1
fi
mkdir -p "$(dirname "$state")"
printf '%s\n' "$image" > "$state"
# Palette shared intentionally; avoid changing it during nested testing.
if [[ ( $mode != restore || $changed == true ) && -z ${BELLATRIX_NESTED:-} ]] && command -v wallust >/dev/null; then
  wallust run "$image"
  bash "$dir/bar-theme.sh" --reload
  swaync-client --reload-css --skip-wait || true
fi
