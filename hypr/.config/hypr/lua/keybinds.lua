local mod = "SUPER"
local terminal = "foot"
local dsp = hl.dsp
local bind = hl.bind
local smart = require("lua.features.smart_launch")
local pads = require("lua.features.scratchpads")
local opacity = require("lua.features.opacity")
local modes = require("lua.features.modes")
local workspaces = require("lua.features.workspaces")


bind(mod .. " + SPACE", dsp.window.close()) -- legacy L4
bind(mod .. " + M", dsp.exit()) -- legacy L5
bind(mod .. " + E", smart.action([[class:(?i)^(thunar|org\.xfce\.thunar)$]], "thunar")) -- legacy L6
bind(mod .. " + F", dsp.window.float({ action = "toggle" })) -- legacy L7
bind(mod .. " + P", dsp.window.pseudo()) -- legacy L8
bind(mod .. " + J", dsp.layout("togglesplit")) -- legacy L9
bind(mod .. " + SHIFT + F", dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" })) -- legacy L10
bind(mod .. " + C", dsp.window.center({})) -- legacy L11

-- Move windows focus with mainMod + arrow keys
bind(mod .. " + left", dsp.focus({ direction = "l" })) -- legacy L14
bind(mod .. " + right", dsp.focus({ direction = "r" })) -- legacy L15
bind(mod .. " + up", dsp.focus({ direction = "u" })) -- legacy L16
bind(mod .. " + down", dsp.focus({ direction = "d" })) -- legacy L17

-- Window Grouping
bind(mod .. " + G", dsp.group.toggle({})) -- legacy L20
bind(mod .. " + H", dsp.group.prev({})) -- legacy L21
bind(mod .. " + U", dsp.group.next({})) -- legacy L22

-- Move windows position
bind(mod .. " + SHIFT + left", dsp.window.move({ direction = "l" })) -- legacy L25
bind(mod .. " + SHIFT + right", dsp.window.move({ direction = "r" })) -- legacy L26
bind(mod .. " + SHIFT + up", dsp.window.move({ direction = "u" })) -- legacy L27
bind(mod .. " + SHIFT + down", dsp.window.move({ direction = "d" })) -- legacy L28
bind(mod .. " + SHIFT + p", dsp.window.pin({})) -- legacy L29

-- Resize active window
bind(mod .. " + ALT + right", dsp.window.resize({ x = 30, y = 0, relative = true }), { locked = true, repeating = true }) -- legacy L32
bind(mod .. " + ALT + left", dsp.window.resize({ x = -30, y = 0, relative = true }), { locked = true, repeating = true }) -- legacy L33
bind(mod .. " + ALT + up", dsp.window.resize({ x = 0, y = -30, relative = true }), { locked = true, repeating = true }) -- legacy L34
bind(mod .. " + ALT + down", dsp.window.resize({ x = 0, y = 30, relative = true }), { locked = true, repeating = true }) -- legacy L35

-- Magic space (psudo minimize window)
bind(mod .. " + grave", dsp.workspace.toggle_special("magic")) -- legacy L38
-- Preserve both legacy actions in their original order.
bind(mod .. " + SHIFT + grave", function()
    hl.dispatch(dsp.window.move({ workspace = "+0", follow = true })) -- legacy L39
    hl.dispatch(dsp.window.move({ workspace = "special:magic", follow = true })) -- legacy L40
end)

-- Switch workspaces with mainMod + [0-9]
bind(mod .. " + 1", dsp.focus({ workspace = 1 })) -- legacy L43
bind(mod .. " + 2", dsp.focus({ workspace = 2 })) -- legacy L44
bind(mod .. " + 3", dsp.focus({ workspace = 3 })) -- legacy L45
bind(mod .. " + 4", dsp.focus({ workspace = 4 })) -- legacy L46
bind(mod .. " + 5", dsp.focus({ workspace = 5 })) -- legacy L47
bind(mod .. " + 6", dsp.focus({ workspace = 6 })) -- legacy L48
bind(mod .. " + 7", dsp.focus({ workspace = 7 })) -- legacy L49
bind(mod .. " + 8", dsp.focus({ workspace = 8 })) -- legacy L50
bind(mod .. " + 9", dsp.focus({ workspace = 9 })) -- legacy L51
bind(mod .. " + equal", dsp.focus({ workspace = "e+1" })) -- legacy L52
bind(mod .. " + minus", dsp.focus({ workspace = "e-1" })) -- legacy L53

-- Move active window to a workspace with mainMod + SHIFT + [0-9]
bind(mod .. " + SHIFT + 1", dsp.window.move({ workspace = 1, follow = true })) -- legacy L56
bind(mod .. " + SHIFT + 2", dsp.window.move({ workspace = 2, follow = true })) -- legacy L57
bind(mod .. " + SHIFT + 3", dsp.window.move({ workspace = 3, follow = true })) -- legacy L58
bind(mod .. " + SHIFT + 4", dsp.window.move({ workspace = 4, follow = true })) -- legacy L59
bind(mod .. " + SHIFT + 5", dsp.window.move({ workspace = 5, follow = true })) -- legacy L60
bind(mod .. " + SHIFT + 6", dsp.window.move({ workspace = 6, follow = true })) -- legacy L61
bind(mod .. " + SHIFT + 7", dsp.window.move({ workspace = 7, follow = true })) -- legacy L62
bind(mod .. " + SHIFT + 8", dsp.window.move({ workspace = 8, follow = true })) -- legacy L63
bind(mod .. " + SHIFT + 9", dsp.window.move({ workspace = 9, follow = true })) -- legacy L64

-- Move active windows (silent)
bind(mod .. " + ALT + 1", dsp.window.move({ workspace = 1, follow = false })) -- legacy L67
bind(mod .. " + ALT + 2", dsp.window.move({ workspace = 2, follow = false })) -- legacy L68
bind(mod .. " + ALT + 3", dsp.window.move({ workspace = 3, follow = false })) -- legacy L69
bind(mod .. " + ALT + 4", dsp.window.move({ workspace = 4, follow = false })) -- legacy L70
bind(mod .. " + ALT + 5", dsp.window.move({ workspace = 5, follow = false })) -- legacy L71
bind(mod .. " + ALT + 6", dsp.window.move({ workspace = 6, follow = false })) -- legacy L72
bind(mod .. " + ALT + 7", dsp.window.move({ workspace = 7, follow = false })) -- legacy L73
bind(mod .. " + ALT + 8", dsp.window.move({ workspace = 8, follow = false })) -- legacy L74
bind(mod .. " + ALT + 9", dsp.window.move({ workspace = 9, follow = false })) -- legacy L75

-- Dynamic workspace navigation (numbered workspaces remain unchanged).
bind(mod .. " + Tab", workspaces.back)
bind(mod .. " + SHIFT + Tab", workspaces.urgent)
bind(mod .. " + 0", workspaces.empty)
bind(mod .. " + SHIFT + 0", function() workspaces.move_empty(true) end)
bind(mod .. " + ALT + 0", function() workspaces.move_empty(false) end)

-- Scroll through existing workspaces with mainMod + scroll
bind(mod .. " + mouse_down", dsp.focus({ workspace = "e+1" })) -- legacy L78
bind(mod .. " + mouse_up", dsp.focus({ workspace = "e-1" })) -- legacy L79

-- Move/resize windows with mainMod + LMB/RMB and dragging
bind(mod .. " + mouse:272", dsp.window.drag(), { mouse = true }) -- legacy L82
bind(mod .. " + mouse:273", dsp.window.resize(), { mouse = true }) -- legacy L83

-- Shortcuts
bind(mod .. " + V", smart.action("class:^clipse$", "kitty --class clipse 'clipse'")) -- legacy L86
bind(mod .. " + Z", smart.action([[class:^(zen|zen-bin|zen-alpha|zen-beta|app\.zen_browser\.zen)$]], "zen-bin")) -- legacy L87
bind(mod .. " + Q", dsp.exec_cmd(terminal)) -- legacy L88
bind(mod .. " + X", dsp.exec_cmd("rofi -show drun")) -- legacy L89
bind(mod .. " + SHIFT + X", dsp.exec_cmd("rofi -show run")) -- legacy L90
bind(mod .. " + W", dsp.exec_cmd("$HOME/.cargo/bin/papers select")) -- legacy L91
-- Desktop modes: the old Classic/Cyber selector becomes a native mode cycle.
bind(mod .. " + SHIFT + T", modes.cycle) -- legacy L92
bind(mod .. " + SHIFT + G", function() modes.toggle("focus") end)
bind(mod .. " + SHIFT + B", function() modes.toggle("performance") end)
bind(mod .. " + T", dsp.exec_cmd("$HOME/.config/waybar/configs/selector.sh")) -- legacy L93
bind(mod .. " + N", dsp.exec_cmd("swaync-client -t -sw")) -- legacy L94
bind(mod .. " + L", dsp.exec_cmd("hyprlock --grace 30")) -- legacy L95
bind(mod .. " + ALT + P", dsp.exec_cmd("hyprpicker -a")) -- legacy L96
bind(mod .. " + SHIFT + H", opacity.toggle) -- legacy L97
bind(mod .. " + O", dsp.exec_cmd("$HOME/.config/hypr/scripts/ollama.sh")) -- legacy L98
bind(mod .. " + K", dsp.exec_cmd("kitty --class blackout 'blackout'")) -- legacy L99
bind("ALT + Control_R", dsp.exec_cmd("killall -SIGUSR1 waybar")) -- legacy L100
-- Legacy L101: exec with empty command; no action to migrate.

-- Native scratchpads (separate from the legacy Magic Space)
pads.bind(mod .. " + SHIFT + Q", {
    name = "scratch-terminal",
    app_id = "hypr-scratch-terminal",
    command = "foot --app-id=hypr-scratch-terminal",
    size = { "monitor_w*0.80", "monitor_h*0.70" },
})

pads.bind(mod .. " + ALT + E", {
    name = "scratch-superfile",
    app_id = "hypr-scratch-superfile",
    command = "foot --app-id=hypr-scratch-superfile spf",
    size = { "monitor_w*0.85", "monitor_h*0.80" },
})

-- Function keys
bind("SHIFT + Print", dsp.exec_cmd("grimshot save area")) -- legacy L104
bind("Print", dsp.exec_cmd("grimshot copy area")) -- legacy L105
bind("XF86Calculator", smart.action([[class:^org\.gnome\.Calculator$]], "gnome-calculator")) -- legacy L106
bind("XF86Search", dsp.exec_cmd("rofi -show drun")) -- legacy L107

-- Media keys
bind("XF86AudioLowerVolume", dsp.exec_cmd("wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%-"), { locked = true, repeating = true }) -- legacy L110
bind("XF86AudioRaiseVolume", dsp.exec_cmd("wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true }) -- legacy L111
bind("XF86AudioMute", dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true }) -- legacy L112
bind("XF86AudioPlay", dsp.exec_cmd("playerctl play-pause"), { locked = true }) -- legacy L113
bind("XF86AudioNext", dsp.exec_cmd("playerctl next"), { locked = true }) -- legacy L114
bind("XF86AudioPrev", dsp.exec_cmd("playerctl previous"), { locked = true }) -- legacy L115
