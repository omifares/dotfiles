hl.config({ input = {
    kb_layout = "us,br",
    kb_options = "grp:alt_space_toggle",
    follow_mouse = 1,
    sensitivity = 0,
} })
-- 0.49 default: 3 fingers. workspace_swipe is no longer the enable switch.
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
