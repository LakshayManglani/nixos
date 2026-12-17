--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- See https://wiki.hypr.land/configuring/core/rules/

-- Example window rules that are useful

local suppressMaximizeRule = hl.window_rule({
    -- Ignore maximize requests from all apps. You'll probably like this.
    name  = "suppress-maximize-events",
    match = { class = ".*" },

    suppress_event = "maximize",
})
-- suppressMaximizeRule:set_enabled(false)

hl.window_rule({
    -- Fix some dragging issues with XWayland
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },

    no_focus = true,
})

-- Layer rules also return a handle.
-- local overlayLayerRule = hl.layer_rule({
--     name  = "no-anim-overlay",
--     match = { namespace = "^my-overlay$" },
--     no_anim = true,
-- })
-- overlayLayerRule:set_enabled(false)

-- Hyprland-run windowrule
hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },

    move  = "20 monitor_h-120",
    float = true,
})

-- Keep video/media apps fully opaque
hl.window_rule({
    name    = "opaque-media",
    match   = { class = "^(mpv|vlc|com\\.obsproject\\.Studio)$" },
    opacity = "1.0 override 1.0 override 1.0 override",
})

-- Keep Ghostty active text crisp at 1.0 so only Ghostty's background-opacity applies
hl.window_rule({
    name    = "ghostty-sharp-text",
    match   = { class = "^(com\\.mitchellh\\.ghostty)$" },
    opacity = "1.0 override 0.55 override 1.0 override",
})

-- Blur translucent Wayland layer surfaces
hl.layer_rule({
    name         = "blur-shell-layers",
    match        = { namespace = "^(waybar|rofi|notifications|hyprlauncher)$" },
    blur         = true,
    ignore_alpha = 0.2,
})
