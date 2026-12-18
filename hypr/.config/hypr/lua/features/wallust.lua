-- Wallust integration | Hyprland 0.55.2
-- Keep the Hyprlang palette as data: Hyprlock still consumes this file.
local M = {}
local profile = require("lua.profile")
local path = profile.root .. "/wallust/wallust-hyprland.conf"
local active, inactive

local function read_palette()
    local file = io.open(path, "r")
    if not file then return nil end

    local colors = {}
    local valid = true
    for line in file:lines() do
        local name = line:match("^%s*%$(color%d+)%s*=")
        if name == "color4" or name == "color8" then
            local value = line:match("^%s*%$color%d+%s*=%s*rgb%((%x%x%x%x%x%x)%)%s*$")
            if not value or colors[name] then
                valid = false
                break
            end
            colors[name] = "rgb(" .. value:upper() .. ")"
        end
    end
    file:close()

    if valid and colors.color4 and colors.color8 then
        return colors.color4, colors.color8
    end
    return nil
end

local function apply(next_active, next_inactive)
    if active == next_active and inactive == next_inactive then return end

    -- Do not change any mode settings, animations or window rules.
    hl.config({
        general = {
            col = {
                active_border = next_active,
                inactive_border = next_inactive,
            },
        },
    })
    active, inactive = next_active, next_inactive
end

-- Safe to call from hyprctl eval after Wallust completes.
-- A missing/invalid palette never replaces the last valid colors.
function M.refresh()
    local next_active, next_inactive = read_palette()
    if not next_active then return false end

    apply(next_active, next_inactive)
    return true
end

function M.start()
    if M.timer then return end

    if not M.refresh() then
        print("Wallust palette unavailable or incomplete; using ZIP snapshot colors")
        apply("rgb(0F6574)", "rgb(A4997E)")
    end

    -- Compatibility fallback for papers, manual wallust runs and other callers.
    -- The wallpaper scripts refresh immediately after successful generation.
    M.timer = hl.timer(M.refresh, { timeout = 5000, type = "repeat" })
end

return M
