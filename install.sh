#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
mode=install
mode_selected=false
full=false
set_fish_shell=false
minimum_hyprland=0.55
backports=trixie-backports

log_info() { printf '[INFO] %s\n' "$*"; }
log_warn() { printf '[WARN] %s\n' "$*" >&2; }
die() { printf '[ERROR] %s\n' "$*" >&2; exit 1; }
confirm() {
  local answer
  read -r -p "$1 [y/N] " answer || return 1
  [[ "$answer" =~ ^([Yy]|[Yy][Ee][Ss])$ ]]
}

usage() {
  cat <<'EOF'
Usage: ./install.sh [--install | --restore | --check] [--full] [--set-fish-shell]

  --install         Install missing desktop dependencies and link dotfiles (default).
  --restore         Check existing dependencies; ask before installing missing ones.
  --check           Simulate Stow only; do not install packages or modify links.
  --full            Also check/install the optional packages/apt-packages.txt manifest.
  --set-fish-shell  Opt in to changing the login shell to Fish.
  --help            Show this help.

Prefer Debian stable for Hyprland >= 0.55; ask before using Backports.
APT sources must already be configured. No automatic system upgrade,
third-party repository setup, config adoption or reboot.
EOF
}

while (( $# )); do
  case "$1" in
    --install|--restore|--check)
      [[ "$mode_selected" == false ]] || die "Choose only one installation mode."
      mode="${1#--}"
      mode_selected=true
      ;;
    --full) full=true ;;
    --set-fish-shell) set_fish_shell=true ;;
    -h|--help) usage; exit 0 ;;
    *) die "Unknown option: $1 (see --help)" ;;
  esac
  shift
done

[[ "$EUID" -ne 0 ]] || die "Run as your normal user, not root."
[[ -n "${HOME:-}" && -d "$HOME" ]] || die "HOME is not a valid directory."
if [[ "$mode" == check && ( "$full" == true || "$set_fish_shell" == true ) ]]; then
  die "--check cannot be combined with --full or --set-fish-shell."
fi

# Catch incomplete checkouts before modifying anything.
hypr_dir="$DOTFILES_DIR/hypr/.config/hypr"
required_modules=(
  hyprland.lua lua/environment.lua lua/monitors.lua lua/settings.lua
  lua/input.lua lua/animations.lua lua/rules.lua lua/keybinds.lua
  lua/autostart.lua lua/profile.lua lua/features/smart_launch.lua
  lua/features/scratchpads.lua lua/features/opacity.lua lua/features/modes.lua
  lua/features/workspaces.lua lua/features/wallust.lua
)
for file in "${required_modules[@]}"; do
  [[ -s "$hypr_dir/$file" ]] || die "Missing Hyprland module: $file. Restore the complete checkout first."
done

# Only directories containing configuration payloads are Stow packages.
stow_packages=()
for dir in "$DOTFILES_DIR"/*; do
  [[ -d "$dir/.config" ]] || continue
  stow_packages+=("${dir##*/}")
done
(( ${#stow_packages[@]} > 0 )) || die "No Stow packages found."
stow_args=(--dir="$DOTFILES_DIR" --target="$HOME" --restow --verbose)
check_links() {
  command -v stow >/dev/null || die "GNU Stow is required (sudo apt install stow)."
  log_info "Checking Stow packages for conflicts..."
  stow --simulate "${stow_args[@]}" -- "${stow_packages[@]}" ||
    die "Stow conflict. Back up and resolve existing files manually; nothing was adopted."
}

if [[ "$mode" == check ]]; then
  check_links
  log_info "Stow simulation passed; no changes made."
  exit 0
fi

# Check conflicts early when Stow is already installed.
if command -v stow >/dev/null; then
  check_links
fi

package_installed() {
  [[ "$(dpkg-query -W -f='${db:Status-Status}' "$1" 2>/dev/null || true)" == installed ]]
}

hyprland_version() {
  local output
  command -v Hyprland >/dev/null || return 1
  output="$(LC_ALL=C Hyprland --version 2>&1)" || return 1
  awk '$1 == "Hyprland" && $2 ~ /^v?[0-9]+\.[0-9]+/ {sub(/^v/, "", $2); print $2; exit}' <<< "$output"
}

compatible_hyprland() {
  local version
  version="$(hyprland_version)" || return 1
  [[ -n "$version" ]] && command -v hyprctl >/dev/null &&
    dpkg --compare-versions "$version" ge "$minimum_hyprland"
}

# Entries are APT package names with their executable, when available.
# An existing executable can satisfy a dependency even if built from source.
desktop_deps=(
  stow:stow git:git curl:curl fish:fish foot:foot kitty:kitty
  thunar:thunar rofi:rofi waybar:waybar
  sway-notification-center:swaync lxqt-policykit:/usr/bin/lxqt-policykit-agent
  pipewire-audio wireplumber:wpctl playerctl:playerctl pavucontrol:pavucontrol
  grimshot:grimshot grim:grim slurp:slurp wl-clipboard:wl-copy
  gnome-calculator:gnome-calculator xwayland:Xwayland xdg-desktop-portal-gtk
  cava:cava fastfetch:fastfetch
)
# DriftWM is optional. On machines where it is installed, provide its own
# screencast backend without changing Hyprland's portal selection.
if command -v driftwm >/dev/null; then
  desktop_deps+=(xdg-desktop-portal-wlr)
fi
hypr_deps=(hypridle:hypridle hyprlock:hyprlock hyprpicker:hyprpicker xdg-desktop-portal-hyprland)
missing_desktop=()
missing_hypr=()
need_hyprland=false
declare -A seen=()

add_missing() {
  local entry="$1" pkg cmd
  local -n result="$2"
  pkg="${entry%%:*}"
  if [[ -n "${seen[$pkg]:-}" ]]; then return; fi
  seen["$pkg"]=1

  if [[ "$entry" == *:* ]]; then
    cmd="${entry#*:}"
    command -v "$cmd" >/dev/null && return
  else
    package_installed "$pkg" && return
  fi
  result+=("$pkg")
}

if ! compatible_hyprland; then
  need_hyprland=true
  missing_hypr+=(hyprland)
fi
seen[hyprland]=1
for entry in "${hypr_deps[@]}"; do add_missing "$entry" missing_hypr; done
for entry in "${desktop_deps[@]}"; do add_missing "$entry" missing_desktop; done

if [[ "$full" == true ]]; then
  manifest="$DOTFILES_DIR/packages/apt-packages.txt"
  [[ -r "$manifest" ]] || die "Cannot read $manifest"
  while IFS= read -r pkg; do
    [[ "$pkg" =~ ^[a-z0-9][a-z0-9+.-]*$ ]] ||
      die "Invalid APT package name in manifest: $pkg"
    add_missing "$pkg" missing_desktop
  done < <(awk '/^[[:space:]]*(#|$)/ {next} {print $1}' "$manifest")
fi

# Read versions actually offered by the Debian 13 suites, rather than the
# global APT candidate (which can prefer a previously installed backport).
repo_hyprland_version() {
  local suite="$1" versions name version origin best=""
  versions="$(LC_ALL=C apt-cache madison hyprland)" || return 1
  while IFS='|' read -r name version origin; do
    version="${version//[[:space:]]/}"
    [[ -n "$version" ]] || continue
    case "$suite" in
      trixie)
        [[ "$origin" =~ [[:space:]]trixie(-updates|-security)?/ ]] || continue ;;
      trixie-backports)
        [[ "$origin" =~ [[:space:]]trixie-backports/ ]] || continue ;;
      *) return 1 ;;
    esac
    if [[ -z "$best" ]] || dpkg --compare-versions "$version" gt "$best"; then
      best="$version"
    fi
  done <<< "$versions"
  printf '%s\n' "$best"
}

if (( ${#missing_hypr[@]} + ${#missing_desktop[@]} > 0 )); then
  log_warn "Missing or incompatible APT dependencies: ${missing_hypr[*]} ${missing_desktop[*]}"
  if [[ "$mode" == restore ]]; then
    confirm "Install missing dependencies before restoring dotfiles?" ||
      die "Restore cancelled. No dotfiles were modified."
  fi

  # shellcheck source=/dev/null
  . /etc/os-release
  [[ "${ID:-}" == debian && "${VERSION_CODENAME:-}" == trixie ]] ||
    die "Automatic package installation targets Debian 13 (trixie)."
  command -v sudo >/dev/null || die "sudo is required for package installation."

  log_info "Refreshing APT metadata (no system upgrade)..."
  sudo apt-get update
  hypr_apt_args=()

  if [[ "$need_hyprland" == true ]]; then
    stable_version="$(repo_hyprland_version trixie)"
    log_info "Debian stable Hyprland: ${stable_version:-not available}"
    if [[ -n "$stable_version" ]] &&
       dpkg --compare-versions "$stable_version" ge "$minimum_hyprland"; then
      # Do not let a configured backports or vendor repository override stable.
      hypr_apt_args=(-t trixie)
      missing_hypr[0]="hyprland=$stable_version"
    else
      confirm "Stable does not provide Hyprland >= $minimum_hyprland. Use $backports?" ||
        die "Installation cancelled. No packages or dotfiles were installed."
      backport_version="$(repo_hyprland_version "$backports")"
      if [[ -z "$backport_version" ]] ||
         ! dpkg --compare-versions "$backport_version" ge "$minimum_hyprland"; then
        die "Compatible Hyprland not available in $backports. Enable the official suite as documented in README and rerun."
      fi
      hypr_apt_args=(-t "$backports")
      missing_hypr[0]="hyprland=$backport_version"
    fi
  elif (( ${#missing_hypr[@]} )); then
    # For an already working compositor, preserve its installed source.
    installed_pkg="$(dpkg-query -W -f='${Version}' hyprland 2>/dev/null || true)"
    if [[ "$installed_pkg" == *~bpo13* ]]; then
      confirm "Hyprland is already from Backports. Install missing Hyprland components from $backports?" ||
        die "Installation cancelled."
      hypr_apt_args=(-t "$backports")
    fi
  fi

  # Simulate both package transactions before installing. The full manifest
  # may require additional repositories that this script does not configure.
  if (( ${#missing_hypr[@]} )); then
    apt-get -s "${hypr_apt_args[@]}" install "${missing_hypr[@]}" ||
      die "Hyprland package plan failed. Check configured repositories."
  fi
  if (( ${#missing_desktop[@]} )); then
    apt-get -s install "${missing_desktop[@]}" ||
      die "Desktop package plan failed. Check repositories or omit --full."
  fi

  if (( ${#missing_hypr[@]} )); then
    sudo apt-get "${hypr_apt_args[@]}" install "${missing_hypr[@]}"
  fi
  if (( ${#missing_desktop[@]} )); then
    sudo apt-get install "${missing_desktop[@]}"
  fi
fi

compatible_hyprland ||
  die "Hyprland >= $minimum_hyprland and hyprctl are required. Check PATH for older local builds."
log_info "Using Hyprland $(hyprland_version)"

# A successful APT transaction does not guarantee each executable is on PATH.
seen=()
missing_hypr=()
missing_desktop=()
for entry in "${hypr_deps[@]}"; do add_missing "$entry" missing_hypr; done
for entry in "${desktop_deps[@]}"; do add_missing "$entry" missing_desktop; done
if (( ${#missing_hypr[@]} + ${#missing_desktop[@]} > 0 )); then
  die "Required dependencies still missing: ${missing_hypr[*]} ${missing_desktop[*]}. Dotfiles were not linked."
fi

# External applications and build tools are not downloaded behind the user's back.
missing_external=()
for cmd in wbg swww wallust clipse spf tschuss zen-bin blackout bluetui ollama; do
  command -v "$cmd" >/dev/null || missing_external+=("$cmd")
done
# DriftWM delegates support for X11 applications to xwayland-satellite.
if command -v driftwm >/dev/null && ! command -v xwayland-satellite >/dev/null; then
  missing_external+=(xwayland-satellite)
fi
for cmd in papers wg-toggle; do
  [[ -x "$HOME/.cargo/bin/$cmd" ]] || missing_external+=("$HOME/.cargo/bin/$cmd")
done
if (( ${#missing_external[@]} )); then
  log_warn "Missing separately installed commands: ${missing_external[*]}"
  log_warn "Install the tools you use separately; see README. Related features will be unavailable."
  if [[ "$mode" == restore ]]; then
    confirm "Continue restoring with these external tools missing?" ||
      die "Restore stopped before linking dotfiles."
  fi
fi

if [[ "$set_fish_shell" == true ]]; then
  command -v fish >/dev/null || die "Fish is required for --set-fish-shell."
fi
check_links
log_info "Linking configurations to $HOME..."
stow "${stow_args[@]}" -- "${stow_packages[@]}"

if [[ "$set_fish_shell" == true ]]; then
  fish_path="$(command -v fish)"
  login_shell="$(getent passwd "$(id -un)" | cut -d: -f7)"
  if [[ "$login_shell" != "$fish_path" ]]; then
    chsh -s "$fish_path"
  fi
fi

if [[ ! -s "$HOME/.config/hypr/wallust/wallust-hyprland.conf" ]]; then
  log_warn "Wallust palette not generated. Follow README before starting Hyprland."
fi
log_info "Dotfiles linked. Review the README post-install checks before starting your session."
