-- Run only when Hyprland starts, never on config reload.
hl.on("hyprland.start", function()
    hl.exec_cmd("wbg -s ~/Pictures/.current_wallpaper &")
    hl.exec_cmd("clipse -listen &")
    hl.exec_cmd("waybar &")
    hl.exec_cmd("hypridle ")
    hl.exec_cmd("/usr/bin/lxqt-policykit-agent &")
    hl.exec_cmd("sleep 0.3 && swaync")
    -- Bluetooth autostart was disabled in the original configuration.
    -- hl.exec_cmd("$HOME/.config/hypr/scripts/bluetooth")
end)
