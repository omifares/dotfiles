-- Native, session-local desktop modes | Hyprland 0.55.2
-- Normal is the single Classic base; modes are reversible overlays.
local M = {}
local base_opacity = require("lua.rules").base_opacity
local current = "normal"
local baseline

-- Waybar consumes this small CSS overlay through the Wallust palette.
-- Keep it separate from the generated colors and the selected Waybar theme.
local mode_css = assert(os.getenv("HOME"), "HOME is unset")
    .. "/.config/waybar/wallust/desktop-mode.css"

local function sync_waybar(mode)
    local css = "/* Managed by Hyprland desktop modes. */\n"
    if mode ~= "normal" then
        -- Use the existing Wallust background, without its normal 25% alpha.
        css = css .. "@define-color background @wallust_opaque_background;\n"
    end

    local existing = io.open(mode_css, "r")
    if existing then
        local previous = existing:read("*a")
        existing:close()
        if previous == css then return end
    end

    -- Replace atomically so a concurrent Waybar reload never reads partial CSS.
    local temporary = mode_css .. ".tmp"
    local file, err = io.open(temporary, "w")
    if not file then
        print("Waybar mode: " .. tostring(err))
        return
    end
    local written, write_error = file:write(css)
    local closed, close_error = file:close()
    if not written or not closed then
        os.remove(temporary)
        print("Waybar mode: " .. tostring(write_error or close_error))
        return
    end
    local renamed, rename_error = os.rename(temporary, mode_css)
    if not renamed then
        os.remove(temporary)
        print("Waybar mode: " .. tostring(rename_error))
        return
    end

    -- SIGUSR2 is the supported Waybar reload signal (including 0.12.0).
    -- If Waybar is not running yet, it will read the overlay at startup.
    hl.exec_cmd('pkill -USR2 -x -u "$(id -u)" waybar >/dev/null 2>&1 || true')
end

local function read(key)
    local value = hl.get_config(key)
    assert(value ~= nil, "Cannot read config: " .. key)
    return value
end

local function read_bool(key)
    local value = read(key)
    if type(value) == "boolean" then return value end
    assert(value == 0 or value == 1, "Expected boolean config: " .. key)
    return value == 1
end

local function capture()
    return {
        gaps_in = read("general.gaps_in"),
        gaps_out = read("general.gaps_out"),
        border_size = read("general.border_size"),
        rounding = read("decoration.rounding"),
        active_opacity = read("decoration.active_opacity"),
        inactive_opacity = read("decoration.inactive_opacity"),
        fullscreen_opacity = read("decoration.fullscreen_opacity"),
        blur = read_bool("decoration.blur.enabled"),
        shadow = read_bool("decoration.shadow.enabled"),
        animations = read_bool("animations.enabled"),
        base_opacity = base_opacity:is_enabled(),
    }
end

local function apply(mode)
    -- Every transition is derived from the same snapshot, never another mode.
    local normal = mode == "normal"
    local focus = mode == "focus"
    local s = baseline

    local blur, shadow = false, false
    local animate = false
    if normal then
        blur, shadow = s.blur, s.shadow
    end
    if mode ~= "performance" then
        animate = s.animations
    end

    -- Do not add a blanket opaque rule: DropShadowWindow must stay invisible.
    -- All existing per-window exceptions and manual opacity tags are retained.
    base_opacity:set_enabled(normal and s.base_opacity or false)

    hl.config({
        general = {
            gaps_in = focus and 0 or s.gaps_in,
            gaps_out = focus and 0 or s.gaps_out,
            border_size = focus and 0 or s.border_size,
        },
        decoration = {
            rounding = normal and s.rounding or 0,
            active_opacity = normal and s.active_opacity or 1.0,
            inactive_opacity = normal and s.inactive_opacity or 1.0,
            fullscreen_opacity = normal and s.fullscreen_opacity or 1.0,
            blur = { enabled = blur },
            shadow = { enabled = shadow },
        },
        animations = { enabled = animate },
    })
end

local labels = {
    normal = "Normal",
    focus = "Focus Mode",
    performance = "Performance Mode",
}

function M.set(mode)
    assert(labels[mode], "Unknown desktop mode")
    if mode == current then return end
    if current == "normal" then
        baseline = capture()
    end

    apply(mode)
    current = mode
    sync_waybar(mode)
    if mode == "normal" then baseline = nil end

    hl.notification.create({
        text = labels[mode],
        timeout = 1800,
        icon = "info",
    })
end

function M.toggle(mode)
    M.set(current == mode and "normal" or mode)
end

function M.cycle()
    local next_mode = {
        normal = "focus",
        focus = "performance",
        performance = "normal",
    }
    M.set(next_mode[current])
end

-- Reloading Hyprland resets session-local modes to Normal, including Waybar.
sync_waybar(current)

return M
