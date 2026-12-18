-- The ZIP contained Classic as its active configuration.
-- Separate state file: never modify the legacy ~/.CURRENT_HYPR_CONFIG.
local root = assert(os.getenv("HOME"), "HOME is unset") .. "/.config/hypr"
local selected = "classic"
local f = io.open(root .. "/lua-theme", "r")
if f then
    local value = f:read("*l")
    f:close()
    if value == "classic" or value == "cyber" then
        selected = value
    else
        print("Invalid lua-theme; using classic")
    end
end
return { root = root, name = selected, classic = selected == "classic" }
