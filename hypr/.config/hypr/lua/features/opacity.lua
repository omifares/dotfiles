-- Native per-window opacity toggle | Hyprland 0.55.2
-- Use a dynamic tag, so removing it restores normal window/theme rules.
local M = {}
local tag = "hypr-manual-opaque"

hl.window_rule({
    match = { tag = tag },
    opaque = true,
    opacity = "1 override 1 override 1 override",
})

function M.toggle()
    local window = hl.get_active_window()
    if not window then
        return
    end

    -- No prefix toggles the dynamic tag on this window only.
    hl.dispatch(hl.dsp.window.tag({ tag = tag, window = window }))
end

return M
