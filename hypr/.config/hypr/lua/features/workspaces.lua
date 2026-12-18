-- Smart Workspaces v1 | Hyprland 0.55.2
-- Dynamic navigation, without assigning applications to fixed workspaces.
local M = {}
local dsp = hl.dsp
local empty_selector = "emptynm"

-- Only visit occupied, regular workspaces on the current monitor.
local function eligible(ws, current, monitor)
    if not ws or ws.special or ws.is_empty or ws.id == current.id then
        return false
    end
    local owner = ws.monitor
    return owner ~= nil and owner.id == monitor.id
end

local function next_occupied(current, monitor)
    local next_ws, first
    for _, ws in ipairs(hl.get_workspaces()) do
        if eligible(ws, current, monitor) then
            if not first or ws.id < first.id then
                first = ws
            end
            if ws.id > current.id and (not next_ws or ws.id < next_ws.id) then
                next_ws = ws
            end
        end
    end
    return next_ws or first
end

function M.back()
    local monitor = hl.get_active_monitor()
    if not monitor then return end

    local current = hl.get_active_workspace(monitor)
    if not current then return end

    -- Prefer native history; a departed empty workspace may no longer exist.
    local previous = hl.get_last_workspace(monitor)
    local target = eligible(previous, current, monitor) and previous
        or next_occupied(current, monitor)
    if target then
        hl.dispatch(dsp.focus({ workspace = target }))
    end
end

function M.empty()
    local current = hl.get_active_workspace()
    if not current or current.is_empty then return end

    -- Native selector: next available empty workspace on this monitor.
    hl.dispatch(dsp.focus({ workspace = empty_selector }))
end

function M.move_empty(follow)
    local window = hl.get_active_window()
    if not window or not window.workspace or window.workspace.special then
        return
    end

    -- Don't accidentally remove a scratchpad window from its special workspace.
    hl.dispatch(dsp.window.move({
        workspace = empty_selector,
        follow = follow,
    }))
end

function M.urgent()
    local window = hl.get_urgent_window()
    if window and window.workspace and not window.workspace.special then
        hl.dispatch(dsp.focus({ window = window }))
    end
end

return M
