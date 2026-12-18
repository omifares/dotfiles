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

require("lua.features.wallust").start()
