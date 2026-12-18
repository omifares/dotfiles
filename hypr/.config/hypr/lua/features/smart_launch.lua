-- Smart Launch v1 | Hyprland 0.55.2
-- Reuse an existing mapped window, otherwise start the application.
-- Selectors use Hyprland's native window matching syntax.
local M = {}

function M.launch(selector, command)
    local window = hl.get_window(selector)

    if window then
        hl.dispatch(hl.dsp.focus({ window = window }))
    else
        hl.dispatch(hl.dsp.exec_cmd(command))
    end
end

-- Build a callback for hl.bind; lookup happens on each key press.
function M.action(selector, command)
    return function()
        M.launch(selector, command)
    end
end

return M
