----------------
----  MISC  ----
----------------

hl.config({
    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo   = true,

        -- Battery & latency optimizations
        vrr = 0,
        animate_manual_resizes = false,
        animate_mouse_windowdragging = false,

        -- Ensure screen always wakes on input when DPMS is off
        key_press_enables_dpms = true,
        mouse_move_enables_dpms = true,
    },
})
