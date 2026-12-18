-- Native scratchpads | Hyprland 0.55.2
-- One dedicated app ID and special workspace per scratchpad.
local M = {}
local dsp = hl.dsp
local pads = {}
local pending = {}

local function toggle(pad)
    hl.dispatch(dsp.workspace.toggle_special(pad.name))
end

-- Explicitly focus the scratchpad after opening it (including first launch).
local function show(pad, window)
    if hl.get_active_special_workspace() ~= window.workspace then
        toggle(pad)
    end
    hl.dispatch(dsp.focus({ window = window }))
end

local function target(pad)
    return hl.get_workspace("special:" .. pad.name)
end

local function in_pad(pad, window)
    local ws = target(pad)
    return ws ~= nil and window.workspace == ws
end

-- Show the newly mapped window only after its static rules were applied.
-- An unrelated window opening must never toggle a scratchpad.
hl.on("window.open", function(window)
    local pad = pads[window.class]
    if not pad or not pending[pad.name] then
        return
    end

    pending[pad.name] = nil

    if in_pad(pad, window) then
        show(pad, window)
    else
        -- A conflicting rule or manual relocation must not hide the window.
        hl.dispatch(dsp.focus({ window = window }))
    end
end)

function M.bind(keys, pad)
    assert(not pads[pad.app_id], "Duplicate scratchpad app ID")
    pads[pad.app_id] = pad

    -- The app ID isolates the rule from ordinary Foot windows.
    hl.window_rule({
        match = { class = "^" .. pad.app_id .. "$" },
        workspace = "special:" .. pad.name .. " silent",
        float = true,
        center = true,
        size = pad.size,
    })

    hl.bind(keys, function()
        local window = hl.get_window("class:^" .. pad.app_id .. "$")
        if window then
            if in_pad(pad, window) then
                if hl.get_active_special_workspace() == window.workspace then
                    toggle(pad)
                else
                    show(pad, window)
                end
            else
                -- If manually moved out of the pad, focus instead of duplicating.
                hl.dispatch(dsp.focus({ window = window }))
            end
            return
        end

        if pending[pad.name] then
            return
        end

        -- Prevent duplicate launches while the application is mapping.
        -- The unique token prevents a stale timeout clearing a newer launch.
        local token = {}
        pending[pad.name] = token
        hl.timer(function()
            if pending[pad.name] == token then
                pending[pad.name] = nil
            end
        end, { timeout = 5000, type = "oneshot" })

        hl.dispatch(dsp.exec_cmd(pad.command))
    end)
end

return M
