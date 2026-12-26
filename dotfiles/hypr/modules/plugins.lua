-----------------------
----    PLUGINS    ----
-----------------------

local enable_dynamic_cursors = false

if not enable_dynamic_cursors then
    return
end

-- Load the dynamic-cursors plugin directly via Hyprland's native Lua loader
pcall(function()
    hl.plugin.load(os.getenv("HOME") .. "/.local/lib/hyprland/dynamic-cursors.so")
end)

-- Configure dynamic-cursors
hl.config({
    plugin = {
        dynamic_cursors = {
            enabled = true,

            -- Mode: "none" (pure shake zoom), or "tilt", "rotate", "stretch"
            mode = "none",

            -- Hyprcursor high-resolution vector scaling (prevents pixelation)
            hyprcursor = {
                enabled = true,
                -- 0: Never use pixelated scaling (always smooth high-res)
                -- 1: Use pixelated only when no high-res image
                -- 2: Always use pixelated scaling
                nearest = 0,
                resolution = -1,
                fallback = "clientside",
            },

            -- Shake-to-find configuration
            shake = {
                enabled = true,
                effects = false,
                ipc = false,
                threshold = 3.0,
                base = 1.0,
                speed = 2.0,
                influence = 5.0,
                limit = 3.0,
                timeout = 1500,
            },
        },
    },
})
