# My Hyprland rice on Debian

A modular, Lua-based Hyprland desktop for Debian, managed with GNU Stow and themed with Wallust.

**Tested on:** Debian GNU/Linux 13 (Trixie), Hyprland 0.55.2, Wayland and Fish. The Lua configuration requires Hyprland **0.55 or newer**; later compositor versions have not been tested.

## Installation

Clone the repository as your regular user, not root:

```bash
git clone https://github.com/omifares/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh --install
```

The installer checks the checkout and existing dependencies, installs missing desktop packages, and links the configurations with GNU Stow. When Hyprland needs to be installed or upgraded:

1. Check the version offered by Debian 13 stable (`trixie`).
2. If it is **>= 0.55**, install that version from stable.
3. Otherwise, ask for permission to use `trixie-backports` and verify that a compatible version is available there.
4. Stop if no compatible version is available or permission is declined.

APT sources must already be configured. Use the Debian release codename (`trixie`) in your stable sources. The script does not change APT sources, perform a system-wide upgrade, adopt existing dotfiles, change your login shell by default, or reboot the machine.

If Backports is required but not enabled, follow the [official Debian Backports instructions](https://backports.debian.org/Instructions/), refresh the APT lists, and rerun the installer. Debian 13 provides Hyprland through [trixie-backports](https://packages.debian.org/trixie-backports/hyprland).

### Restore or update an existing system

```bash
cd ~/dotfiles
git pull --ff-only
./install.sh --restore
```

Restore checks the installed compositor version and required commands/packages. It preserves a compatible existing Hyprland or custom Waybar build, reports missing dependencies, and asks before installing them. Missing separately installed applications are reported as well; the script asks whether to continue restoring without them.

For a read-only Stow conflict check (requires GNU Stow):

```bash
./install.sh --check
```

Optional flags:

| Flag | Purpose |
| --- | --- |
| `--full` | Also install/check the complete package manifest at `packages/apt-packages.txt`. Some entries require manually configured vendor APT repositories; this is not needed for the desktop alone. |
| `--set-fish-shell` | Opt in to changing your login shell to Fish. |

The installer never executes `stow --adopt`. If a conflict is reported, back up the affected files and resolve it manually before retrying. Existing configs and the original Hyprlang configuration are not automatically deleted.

### Post-install setup

The APT bootstrap is not a complete unattended deployment of every application in this rice. Install any separately distributed tools you use:

| Tool | Used for |
| --- | --- |
| Wallust (tested with 3.4.0) | Dynamic color templates |
| `wbg`, `swww` / `swww-daemon` | Startup wallpaper and wallpaper transitions |
| `papers` | Wallpaper picker (`~/.cargo/bin/papers`) |
| Clipse | Clipboard history |
| Superfile (`spf`) | File manager scratchpad |
| tschuss | Waybar power menu |
| Zen Browser (`zen-bin`) | Browser shortcut |
| blackout, bluetui, Ollama | Additional shortcuts and utilities |
| `wg-toggle` | Optional Waybar VPN module (`~/.cargo/bin/wg-toggle`) |
| JetBrains Mono Nerd Font | Icons and typography |

**Waybar compatibility:** Debian 13's stock Waybar 0.12.0 uses legacy IPC for workspace clicks. With the Lua config, use a build containing Lua dispatch support (see [upstream PR #5013](https://github.com/Alexays/Waybar/pull/5013)) or a patched 0.12.0 build. This repository configures Lua dispatch for scrolling; the installer does not build or patch Waybar itself.

**Generate the initial palette before starting the session.** Wallust outputs are intentionally excluded from Git where listed in `.gitignore`, but Hyprlock, Waybar and other applications consume them. With Wallust installed, choose a real image and run:

```bash
wallust run ~/Pictures/wallpapers/example.jpg
```

The current Wallust template also writes to the tracked Cava configuration. Review `git status` after regenerating colors; do not commit incidental palette changes.

The startup wallpaper is loaded by `wbg` from `~/Pictures/.current_wallpaper`. Provide that image or symlink yourself. Review these machine-specific settings before starting:

- `hypr/.config/hypr/lua/monitors.lua`: defaults to 1920x1080 at 74.97 Hz.
- `hypr/.config/hypr/lua/input.lua`: keyboard and input preferences.
- `hypr/.config/hypr/lua/environment.lua`: locale settings (including `en_US.UTF-8`).
- `hypr/.config/hypr/hyprlock.conf`: optional profile image at `~/Pictures/profile/chef.png`.

Start a Hyprland session from a display manager or TTY. Inside Hyprland, validate:

```bash
hyprctl version
hyprctl configerrors
hyprctl monitors
hyprctl binds
```

## Configuration and management

Each Stow package mirrors its target configuration path, e.g. `hypr/.config/hypr` → `~/.config/hypr`. Edits to linked files are reflected in the checkout and can be committed normally.

The active compositor configuration is `~/.config/hypr/hyprland.lua`. Hyprlock and Hypridle retain their separate configuration formats.

```text
hypr/.config/hypr/
├── hyprland.lua
├── lua/
│   ├── environment.lua
│   ├── monitors.lua
│   ├── settings.lua
│   ├── input.lua
│   ├── animations.lua
│   ├── rules.lua
│   ├── keybinds.lua
│   ├── autostart.lua
│   ├── profile.lua
│   └── features/
│       ├── smart_launch.lua
│       ├── scratchpads.lua
│       ├── opacity.lua
│       ├── modes.lua
│       ├── wallust.lua
│       └── workspaces.lua
├── hypridle.conf
└── hyprlock.conf
```

Legacy Hyprlang files are retained separately for reference; the Lua modules define the active desktop behavior.

## Native Lua features

- **Smart Launch:** focus an existing matching application window or launch it if absent.
- **Scratchpads:** dedicated special workspaces for Foot and Superfile, with autofocus on show and duplicate-launch protection.
- **Smart Workspaces:** previous-workspace navigation with an occupied-workspace fallback, empty workspace creation and window moves, plus urgent-window focus.
- **Per-window opacity:** toggle an opaque override without replacing the other window rules.
- **Desktop modes:** Normal, Focus (no gaps/borders, blur or shadows) and Performance (no animations, blur or shadows). Modes restore the previous baseline and are session-local. Waybar themes using Wallust's background color become opaque in Focus and Performance, then return to their normal opacity. After updating from an older configuration, regenerate the Wallust palette once.
- **Wallust integration:** update border colors from the generated palette without a full compositor reload or resetting the desktop mode. A five-second fallback timer covers external palette changes.

## Experimental DriftWM session

The `driftwm` Stow package adds a separate infinite-canvas Wayland desktop.
The final profile targets DriftWM **0.24.0** on Bellatrix.
Hyprland remains the primary desktop. The installer discovers the new
package automatically but does not build DriftWM or change greetd.

To migrate a previously installed standalone Bellatrix DriftWM profile, log
out of DriftWM first. From Hyprland (or a TTY), preserve the old profile if
it is a real directory, then preview and link only the new package:

```bash
cd ~/dotfiles
if [ -d "$HOME/.config/driftwm" ] && [ ! -L "$HOME/.config/driftwm" ]; then
    mv "$HOME/.config/driftwm" "$HOME/.config/driftwm.pre-stow.$(date +%s)"
fi
stow --simulate --verbose --target="$HOME" driftwm
stow --verbose --target="$HOME" driftwm
driftwm --check-config
```

The configuration can also be edited directly in
`driftwm/.config/driftwm/config.toml`. Requires Python 3.11+ for the TOML-aware
wallpaper helper and the Waybar layout display. Shared applications (Foot,
Kitty, Rofi, SwayNC, Clipse, Wallust, swww, grimshot, wpctl and playerctl) use
the existing dotfiles. The Waybar profile uses the shared Wallust palette and hardware/audio/network
modules with DriftWM-specific opaque styling. The local module ordering is
preserved. Optional DriftWM IPC bookmark and title modules are defined but not
enabled. To enable them, add "group/spaces" to modules-left and/or
"custom/drift-title" to modules-center in bar.json. The active bookmark is
highlighted when it is visible in the canvas viewport; between bookmarks none
is active.
The status helper shares a short-lived IPC cache per Wayland display.
The generated CSS, Waybar PID and diagnostic log stay in the Wayland runtime
directory (bellatrix-driftwm-$WAYLAND_DISPLAY). The bar supervisor restarts
only its own Waybar when Wallust replaces the generated CSS, without SIGUSR2.
To reload the bar after editing or changing the palette, run inside DriftWM:

```bash
bash ~/.config/driftwm/bar-theme.sh --reload
```

The wallpaper selector also calls this script after updating Wallust.

### Power menu and session

The shared `tschuss` Stow package contains the DriftWM-specific files
`driftwm.conf` and `driftwm.css`. Link both packages with
`stow -R driftwm tschuss` if they are already managed by Stow.
The power button calls Tschüss with both `-c` and `-s` (the older CLI can
discard a custom path if its counterpart is omitted). Logout uses
`driftwm msg action quit`; the lock action retains the existing
`hyprlock` command. Confirm lock compatibility on the target compositor.
The DriftWM style imports the shared CSS and applies Wallust's opaque
background and lightly contrasting buttons. The Hyprland files are unchanged.
Middle and right clicks on the power button still select wallpapers.

Each login starts at home (0, 0) with zoom 1.0, without restoring previously
open windows or the last camera position. Bookmarks persist. Explicitly
suspended windows from an older session can still be dismissed with
Super+Space. The original Super+Z (exec zen-bin) is unchanged.


### Login and testing

If the existing **DriftWM (Bellatrix)** entry already works in tuigreet,
keep it. For a new machine with the same compiled binary location, the
package includes a desktop entry to install explicitly:

```bash
sudo install -Dm644 driftwm/.config/driftwm/bellatrix-drift.desktop \
    /usr/share/wayland-sessions/bellatrix-drift.desktop
```

This entry launches /usr/local/bin/driftwm directly. If the upstream
driftwm.desktop entry also appears, select the Bellatrix entry; the package
does not remove the upstream session or start driftwm.service. Avoid
launching a native compositor while another is using the same seat.

For a nested test inside Hyprland:

```bash
BELLATRIX_NESTED=1 driftwm --backend winit
```

In nested mode the Clipse listener and SwayNC autostart are skipped, and
wallpaper selections do not regenerate the shared Wallust palette.

### X11 compatibility and screen recording

DriftWM 0.19.0 uses xwayland-satellite (version 0.7 or newer) for X11
applications. Without it, Chromium/Electron applications using the X11
backend may fail with "Missing X server or $DISPLAY". The installer reports
a missing satellite when DriftWM is installed; it does not download or build
it automatically.

Install the satellite separately from distribution packages if available, or
build a compatible tagged release from
[upstream](https://github.com/Supreeeme/xwayland-satellite). Make sure the
binary is on the compositor's PATH. Set an explicit path in the existing
TOML only if needed, e.g.:

```toml
[xwayland]
enabled = true
path = "/home/serafim/.cargo/bin/xwayland-satellite"
```

Reopen the native DriftWM session, then check DISPLAY and the satellite
process. Keep the direct Bellatrix login entry while using it; do not start
a separate driftwm.service against the same seat.

The DriftWM package includes its own XDG Desktop Portal configuration,
matching the DriftWM v0.19.0 upstream preferences. It does not alter
Hyprland's portal configuration. On systems with DriftWM installed,
install.sh checks for xdg-desktop-portal-wlr. Debian 13 ships 0.7.1, which
has been validated for monitor capture on Bellatrix. DriftWM upstream
recommends WLR >= 0.8.0 or the COSMIC backend; individual window capture
requires the appropriate compositor protocols and a capable portal. The
installer does not upgrade or compile portal packages.

If you created `~/.config/xdg-desktop-portal/driftwm-portals.conf` manually,
keep a backup elsewhere before restowing the DriftWM package to avoid a
Stow conflict:

```bash
portal="$HOME/.config/xdg-desktop-portal/driftwm-portals.conf"
if [ -f "$portal" ] && [ ! -L "$portal" ]; then
    mkdir -p "$HOME/.local/state/bellatrix-driftwm"
    mv "$portal" "$HOME/.local/state/bellatrix-driftwm/driftwm-portals.$(date +%s).bak"
fi
stow --simulate --verbose --restow --target="$HOME" driftwm
stow --verbose --restow --target="$HOME" driftwm
```

Run these checks inside the native DriftWM session. If switching between
compositors left a stale portal environment, close active screen shares
before restarting the portal services:

```bash
dbus-update-activation-environment --systemd \
    WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE
systemctl --user restart xdg-desktop-portal-wlr.service
systemctl --user restart xdg-desktop-portal.service
busctl --user get-property org.freedesktop.portal.Desktop \
    /org/freedesktop/portal/desktop org.freedesktop.portal.ScreenCast \
    AvailableSourceTypes
```

For OBS, open with `env QT_QPA_PLATFORM=wayland obs` if the default launch
fails. Add a Screen Capture (PipeWire) source in a separate scene
(`u 1` means monitor capture). Keep existing XComposite sources in their
original scenes; they are unavailable when OBS runs with the native
Wayland backend. Do not set global Qt variables just for OBS.

### DriftWM keybinds and mouse

| Shortcut | Action |
| --- | --- |
| Mod+Q / Mod+Space / Mod+M | Foot / close / exit session |
| Mod+X / Mod+Shift+X | Rofi application / command launcher |
| Alt+Space / Mod+Shift+L | Switch US/BR keyboard layout |
| Mod+Arrows / Mod+Shift+Arrows | Center adjacent window / nudge window |
| Mod+Alt+Arrows | Resize focused window |
| Mod+left mouse drag / Mod+right mouse drag | Move / resize window |
| Mod+Shift+left/right mouse drag | Move / resize snapped cluster |
| Mod+left mouse drag on empty canvas | Pan canvas |
| Mod+1..9 / Mod+Shift+1..9 | Go to bookmark / move window to bookmark |
| Mod+Ctrl+1..9 | Set bookmark at current viewport |
| Mod+F / Mod+Shift+F | Fit window / fullscreen |
| Mod+equal/minus / Mod+0 | Zoom / reset zoom |
| Mod+Ctrl+W | Fit all windows in view |
| Mod+V / Mod+N | Clipse history / notifications |
| Mod+W / Mod+Shift+W | Select / random wallpaper |
| Mod+Shift+C | Reload configuration |

Mod defaults to Super natively and follows the compositor's nested defaults.
The canvas bookmarks are points, not isolated Hyprland workspaces. Scratchpads,
desktop modes and smart-launch logic have not been ported.

### Infinite canvas wallpapers

The default background is a native repeating tile. Super+W opens the
Rofi picker for JPG, PNG or WebP images from `~/Pictures/wallpapers` and
Super+Shift+W picks an image at random. The helper converts the first frame
to a managed PNG using FFmpeg or ImageMagick, atomically replaces it, calls
`driftwm msg action reload-config` and regenerates the shared Wallust palette.
The source path and generated image are stored under
`~/.local/state/bellatrix-driftwm/`, outside the repository.

```toml
[background]
type = "tile"
path = "~/.local/state/bellatrix-driftwm/tile.png"
mirror_tile = true
```

The image moves and zooms with the canvas. Mirroring hides seams; set
mirror_tile = false for a seamless texture. The first launch restores the
generated tile or initializes it from the last external wallpaper or a
random image. If no images are present, put one in the wallpaper directory
and use Super+W. Install FFmpeg or ImageMagick if neither is present.

For a manually managed image, set path to your own file; the picker will
not overwrite that file. The v0.19 reference also supports tiled pyramidal
TIFF images in tile mode by manually setting path. Use type = "wallpaper"
for a fixed image, "default" for the dot grid, "shader" for GLSL or "none"
for the original swww wallpaper picker. Reopen the session when switching
from an existing external swww background.

The package does not edit any Hyprland files. Generated Wallust palettes remain
shared and may affect both sessions. The existing Wallust configuration can
also update tracked templates; review git status afterward.

## Tools and stack

- [Hyprland](https://wiki.hypr.land/) — Wayland compositor
- [GNU Stow](https://www.gnu.org/software/stow/) — dotfiles
- [Wallust](https://codeberg.org/explosion-mental/wallust) — dynamic colors
- [Waybar](https://github.com/Alexays/Waybar) and [SwayNC](https://github.com/ErikReider/SwayNotificationCenter) — bar and notifications
- [Foot](https://codeberg.org/dnkl/foot), [Kitty](https://sw.kovidgoyal.net/kitty/) and [Fish](https://fishshell.com/) — terminal and shell
- [Rofi](https://github.com/davatorium/rofi) — launcher
- [Neovim](https://neovim.io/), [Zed](https://zed.dev/) — editors
- [Nerd Fonts](https://github.com/ryanoasis/nerd-fonts) — fonts
- PipeWire, WirePlumber and Playerctl — audio and media

## Keybinds

### Applications

| Key | Action |
| --- | --- |
| `Super + X` / `Super + Shift + X` | Rofi application / command launcher |
| `Super + Q` | New Foot terminal |
| `Super + E` | Smart Launch Thunar |
| `Super + Z` | Smart Launch Zen Browser |
| `Super + V` | Smart Launch Clipse |
| `Super + Shift + Q` | Toggle terminal scratchpad |
| `Super + Alt + E` | Toggle Superfile scratchpad |
| `Super + W` | Wallpaper selection |
| `Super + T` | Waybar theme selection |
| `Super + N` | Notifications panel |
| `Super + L` | Lock screen |
| `Super + Alt + P` | Color picker |
| `Super + O` | Ollama launcher |
| `Super + K` | Blackout |
| `Super + M` | Exit Hyprland |
| `Print` / `Shift + Print` | Copy / save screenshot area |

The power menu (tschuss) is opened through the Waybar power button.

### Window management

| Key | Action |
| --- | --- |
| `Super + Arrows` | Change window focus |
| `Super + Space` | Close active window |
| `Super + Shift + Arrows` | Move active window |
| `Super + Alt + Arrows` | Resize active window |
| `Super + F` / `Super + Shift + F` | Toggle floating / fullscreen |
| `Super + P` | Toggle pseudotiling |
| `Super + J` | Toggle split |
| `Super + C` | Center window |
| `Super + Shift + P` | Pin floating window |
| `Super + G` | Toggle window group |
| `Super + H` / `Super + U` | Previous / next grouped window |
| `Super + Left / Right mouse drag` | Move / resize window |
| `Super + Shift + H` | Toggle per-window opacity |

### Workspaces and modes

| Key | Action |
| --- | --- |
| `Super + 1–9` | Switch workspace |
| `Super + Shift + 1–9` | Move window and follow |
| `Super + Alt + 1–9` | Move window without following |
| `Super + = / -` or `Super + Scroll` | Navigate existing workspaces |
| `Super + Tab` | Previous occupied workspace; fallback to next occupied on the current monitor |
| `Super + Shift + Tab` | Focus urgent window |
| `Super + 0` | Open an empty workspace if the current one is occupied |
| `Super + Shift + 0` | Move to empty workspace and follow |
| `Super + Alt + 0` | Move to empty workspace without following |
| `Super + Grave` / `Super + Shift + Grave` | Toggle Magic Space / move window to it |
| `Super + Shift + G` | Toggle Focus Mode |
| `Super + Shift + B` | Toggle Performance Mode |
| `Super + Shift + T` | Cycle Normal → Focus → Performance → Normal |

### Media keys

| Key | Action |
| --- | --- |
| Audio Play | Play/pause |
| Audio Mute | Toggle mute |
| Audio Next / Previous | Next / previous track |
| Volume Up / Down | Volume control |

## Screenshots

<details>
  <summary>Show desktop screenshots</summary>

  ### Home
  ![Home](.github/assets/hero.png)

  ### Rofi Launcher
  ![Rofi Launcher](.github/assets/rofi.png)

  ### Coding Workspace
  ![Coding workspace](.github/assets/coding.png)
</details>

## License

MIT License.
