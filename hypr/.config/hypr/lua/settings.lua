local profile = require("lua.profile")
hl.config({
    general = {
        -- 0.49 parsed 2.5 using std::stoi -> 2.
        gaps_in = 2,
        gaps_out = 5,
        border_size = 1,
        layout = "dwindle",
    },
    decoration = {
        rounding = 5,
        fullscreen_opacity = 1.0,
        blur = {
            enabled = true,
            size = 6,
            passes = 3,
            ignore_opacity = true,
            xray = false,
            new_optimizations = true,
        },
    },
    dwindle = {
        -- pseudotile option removed in 0.55; keybind still toggles it.
        preserve_split = true,
    },
    cursor = { inactive_timeout = 2 },
    misc = { disable_hyprland_logo = true, disable_splash_rendering = true },
})

local function borders(active, inactive)
    hl.config({ general = { col = { active_border = active, inactive_border = inactive } } })
end

-- Read the existing Wallust Hyprlang palette as DATA, never execute it.
-- Keep the file format unchanged: Hyprlock also consumes it.
local function palette()
    local f = io.open(profile.root .. "/wallust/wallust-hyprland.conf", "r")
    if not f then return nil end
    local colors = {}
    for line in f:lines() do
        local name, value = line:match("^%s*%$(color%d+)%s*=%s*rgb%((%x%x%x%x%x%x)%)%s*$")
        if name then colors[name] = "rgb(" .. value:upper() .. ")" end
    end
    f:close()
    if colors.color4 and colors.color8 then
        return colors.color4, colors.color8
    end
    return nil
end
local active, inactive = palette()
if not active then
    print("Wallust palette unavailable or incomplete; using ZIP snapshot colors")
    active, inactive = "rgb(0F6574)", "rgb(A4997E)"
end
borders(active, inactive)
-- Wallust writes a non-Lua file, outside the require() watcher.
-- Poll read-only; apply only when both colors are valid and changed.
profile.wallust_timer = hl.timer(function()
    local next_active, next_inactive = palette()
    if next_active and (next_active ~= active or next_inactive ~= inactive) then
        borders(next_active, next_inactive)
        active, inactive = next_active, next_inactive
    end
end, { timeout = 1000, type = "repeat" })
