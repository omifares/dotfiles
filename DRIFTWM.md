# DriftWM on Debian

The `driftwm` Stow package adds a separate infinite-canvas Wayland desktop.
The final profile targets DriftWM **0.24.0** on Bellatrix.
Hyprland remains the primary desktop. The installer discovers the new
package automatically but does not build DriftWM or change greetd.

## Installation and configuration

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

## Power menu and session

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


## Login and testing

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

## X11 compatibility and screen recording

The original DriftWM 0.19.0 setup used xwayland-satellite (version 0.7 or newer)
for X11 applications. Without it, Chromium/Electron applications using the X11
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

## DriftWM keybinds and mouse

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

## Infinite canvas wallpapers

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
not overwrite that file. The v0.19 reference also supported tiled pyramidal
TIFF images in tile mode by manually setting path. Use type = "wallpaper"
for a fixed image, "default" for the dot grid, "shader" for GLSL or "none"
for the original swww wallpaper picker. Reopen the session when switching
from an existing external swww background.

The package does not edit any Hyprland files. Generated Wallust palettes remain
shared and may affect both sessions. The existing Wallust configuration can
also update tracked templates; review git status afterward.
