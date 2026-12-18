-- Classic is now the single base configuration.
-- Keep compatibility fields for any existing modules; ignore the old lua-theme marker.
local root = assert(os.getenv("HOME"), "HOME is unset") .. "/.config/hypr"
return { root = root, name = "classic", classic = true }
