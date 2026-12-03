--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- Smart gaps (remove gaps/borders when only one tiled window)
hl.workspace_rule({
    workspace = "w[tv1]",
    gaps_out = 0,
    gaps_in = 0,
})

hl.window_rule({
    name = "no-gaps-single",
    match = {
        float = false,
        workspace = "w[tv1]",
    },

    border_size = 0,
    rounding = 0,
})

-- Ignore maximize requests
hl.window_rule({
    name = "suppress-maximize-events",
    match = { class = ".*" },

    suppress_event = "maximize",
})

-- Fix XWayland drag issues
hl.window_rule({
    name = "fix-xwayland-drags",
    match = {
        class = "^$",
        title = "^$",
        xwayland = true,
        float = true,
        fullscreen = false,
        pin = false,
    },

    no_focus = true,
})

-- Hyprland launcher
hl.window_rule({
    name = "move-hyprland-run",
    match = { class = "hyprland-run" },

    float = true,
    move = "20 monitor_h-120",
})

-- Picture-in-Picture windows
hl.window_rule({
    name = "pip",
    match = {
        title = "Picture-in-Picture",
    },

    float = true,
    pin = true,
    size = "640 360",
    move = "100%-660 100%-380",
    opacity = "0.92 0.78",
    suppress_event = "activate fullscreen maximize",
})

-- Common dialogs
hl.window_rule({
    name = "dialogs",
    match = {
        title = "Open File|Save File|Choose Files",
    },

    float = true,
    center = true,
})

-- Polkit authentication agent
hl.window_rule({
    name = "polkit-agent",
    match = {
        class = "hyprpolkitagent|polkit-gnome-authentication-agent-1|org.freedesktop.impl.portal.desktop.hyprland",
    },

    float = true,
    center = true,
    pin = true,
})

-- Generic GTK/Qt dialogs ("Confirm", "Warning", "About", etc.)
hl.window_rule({
    name = "generic-dialogs",
    match = {
        title = "^(Confirm|Warning|Error|About|Properties|Preferences|Settings)$",
    },

    float = true,
    center = true,
})

-- Color picker windows
hl.window_rule({
    name = "color-picker",
    match = {
        title = "Color Picker|Pick a Color|Choose Color",
    },

    float = true,
    center = true,
})

-- PipeWire Volume Control
hl.window_rule({
    name = "pwvucontrol",
    match = {
        class = "com.saivert.pwvucontrol|pwvucontrol",
    },

    float = true,
    size = "900 600",
    center = true,
})

-- Bluetooth Manager
hl.window_rule({
    name = "blueman-manager",
    match = {
        class = "blueman-manager|.blueman-manager-wrapped",
    },

    float = true,
    size = "800 500",
    center = true,
})

-- Chat apps: WhatsApp Lite and Messenger Lite (floating)
hl.window_rule({
    name = "whatsapp-lite",
    match = {
        class = "whatsapp-lite",
    },

    float = true,
    size = "1120 780",
    center = true,
})

hl.window_rule({
    name = "messenger-lite",
    match = {
        class = "messenger-lite",
    },

    float = true,
    size = "1120 780",
    center = true,
})

hl.window_rule({
    name = "youtube-lite",
    match = {
        class = "youtube-lite",
    },

    float = true,
    size = "1280 800",
    center = true,
})

-- Network & System Utilities
hl.window_rule({
    name = "network-tools",
    match = {
        class = "nm-connection-editor|org.twpayne.iwgtk|iwgtk|nwg-look",
    },

    float = true,
    size = "800 550",
    center = true,
})

-- PipeWire Audio Patchbay
hl.window_rule({
    name = "helvum",
    match = {
        class = "org.pipewire.Helvum|helvum",
    },

    float = true,
    size = "900 600",
    center = true,
})

-- Android Screen Mirroring (preserve aspect ratio)
hl.window_rule({
    name = "scrcpy",
    match = {
        class = "scrcpy",
    },

    float = true,
    center = true,
})

-- LocalSend (AirDrop alternative)
hl.window_rule({
    name = "localsend",
    match = {
        class = "org.localsend.localsend_app|localsend_app|localsend",
    },

    float = true,
    size = "850 650",
    center = true,
})

-- Media & Quick Viewers
hl.window_rule({
    name = "media-previewers",
    match = {
        class = "org.gnome.Loupe|featherpad|gsimplecal",
    },

    float = true,
    center = true,
})

-- Standalone MPV Video Player
hl.window_rule({
    name = "mpv",
    match = {
        class = "mpv",
    },

    float = true,
    size = "1100 650",
    center = true,
})

-- Xtreme Download Manager (XDM)
hl.window_rule({
    name = "xdm",
    match = {
        class = "(?i).*xdm.*",
    },

    float = true,
    center = true,
})
