-- Base opacity stays before the shared rules; modes can disable just this rule.
local base_opacity = hl.window_rule({ match = { title = "(.*)" }, opacity = "0.8" })

hl.window_rule({ match = { fullscreen = true }, opacity = "1.0" }) -- legacy L1

-- Waybar
hl.layer_rule({ match = { namespace = "waybar" }, blur = true }) -- legacy L4

-- Kitty
-- windowrule = opacity 0.5 override, class:(kitty)

-- Scrcpy
hl.window_rule({ match = { class = "(scrcpy)" }, keep_aspect_ratio = true }) -- legacy L10
hl.window_rule({ match = { class = "(scrcpy)" }, opacity = "1" }) -- legacy L11

-- Games
hl.window_rule({ match = { class = "(Steam)" }, float = true }) -- legacy L14
hl.window_rule({ match = { initial_title = "^(Steam Big Picture Mode)$" }, fullscreen = true }) -- legacy L15
hl.window_rule({ match = { class = "(steam_app_)(.*)" }, opacity = "1" }) -- legacy L16
hl.window_rule({ match = { initial_title = "(DropShadowWindow)" }, opacity = "0" }) -- legacy L17
hl.window_rule({ match = { initial_title = "(DropShadowWindow)" }, no_blur = true }) -- legacy L18
hl.window_rule({ match = { initial_title = "(DropShadowWindow)" }, no_focus = true }) -- legacy L19
hl.window_rule({ match = { class = "^(steam_app_480)$", title = "^()$" }, workspace = "special silent" }) -- legacy L20
-- windowrulev2 = nofocus, class:^(steam_app_480)$, title:^()$
hl.window_rule({ match = { initial_class = "^(steam_app_480)$", title = "^()$" }, workspace = "9 silent" }) -- legacy L22

-- windowrulev2 = fullscreen, initialTitle:^(Forza Horizon 5)$

hl.window_rule({ match = { class = "^(steam_app_0)$", initial_title = "^(.*)$" }, fullscreen = true }) -- legacy L26

-- windowrulev2 = idleinhibit focus, class:^(heroic)$
hl.window_rule({ match = { fullscreen = true }, idle_inhibit = "fullscreen" }) -- legacy L29

-- Rofi
hl.layer_rule({ match = { namespace = "rofi" }, blur = true }) -- legacy L32
hl.window_rule({ match = { class = "(rofi)" }, stay_focused = true }) -- legacy L33

-- Polkit
hl.window_rule({ match = { class = "(lxqt-policykit)" }, float = true }) -- legacy L36

-- Clipse
hl.window_rule({ match = { class = "(clipse)" }, center = true }) -- legacy L39
hl.window_rule({ match = { class = "(clipse)" }, float = true }) -- legacy L40
hl.window_rule({ match = { class = "(clipse)" }, size = { 960, 560 } }) -- legacy L41

-- QEMU
hl.window_rule({ match = { title = "^(.*)(QEMU/KVM)$" }, float = true }) -- legacy L44
-- windowrule = size 1200 800 override, title:^(.*)(QEMU/KVM)$
hl.window_rule({ match = { title = "^(.*)(QEMU/KVM)$" }, keep_aspect_ratio = true }) -- legacy L46
hl.window_rule({ match = { title = "^(.*)(QEMU/KVM)$" }, opacity = "1" }) -- legacy L47

-- Picture in picture
hl.window_rule({ match = { title = "^(Picture-in-Picture)$" }, float = true }) -- legacy L50
hl.window_rule({ match = { title = "^(Picture-in-Picture)$" }, keep_aspect_ratio = true }) -- legacy L51
hl.window_rule({ match = { title = "^(Picture-in-Picture)$" }, opacity = "1" }) -- legacy L52

-- YouTube
hl.window_rule({ match = { title = "^(.*)( - YouTube)(.*)$" }, opacity = "1" }) -- legacy L55

-- VLC
hl.window_rule({ match = { class = "^(vlc)$" }, opacity = "1" }) -- legacy L58

-- tschuss
hl.window_rule({ match = { class = "(tschuss)" }, float = true }) -- legacy L61
hl.window_rule({ match = { class = "(tschuss)" }, move = { "monitor_w*0.005", "monitor_h*0.05" } }) -- legacy L62
hl.window_rule({ match = { class = "(tschuss)" }, stay_focused = true }) -- legacy L63

-- Ollama Hypr
hl.window_rule({ match = { class = "(hypr-ollama)" }, float = true }) -- legacy L66
hl.window_rule({ match = { class = "(hypr-ollama)" }, center = true }) -- legacy L67
hl.window_rule({ match = { class = "(hypr-ollama)" }, size = { 960, 560 } }) -- legacy L68

-- Blackout
hl.window_rule({ match = { class = "(blackout)" }, center = true }) -- legacy L71
hl.window_rule({ match = { class = "(blackout)" }, float = true }) -- legacy L72
hl.window_rule({ match = { class = "(blackout)" }, size = { 960, 560 } }) -- legacy L73

-- Swaync
hl.layer_rule({ match = { namespace = "swaync-control-center" }, blur = true }) -- legacy L76
hl.layer_rule({ match = { namespace = "swaync-notification-window" }, blur = true }) -- legacy L77
hl.layer_rule({ match = { namespace = "swaync-control-center" }, ignore_alpha = 0 }) -- legacy L78
hl.layer_rule({ match = { namespace = "swaync-notification-window" }, ignore_alpha = 0 }) -- legacy L79

return { base_opacity = base_opacity }
