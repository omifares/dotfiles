local profile = require("lua.profile")
hl.monitor({
    output = "",
    mode = profile.classic and "1920x1080@74.97" or "preferred",
    position = "auto",
    scale = profile.classic and "auto" or 1,
    vrr = 1,
})
