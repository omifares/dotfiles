# My Hyprland rice on Debian

A modular, Lua-based Hyprland desktop for Debian, managed with GNU Stow and themed with Wallust.

An optional DriftWM session is documented separately in [DRIFTWM.md](DRIFTWM.md).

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
