---------------------
---- KEYBINDINGS ----
---------------------

-- Main modifier (Windows/Super key)
mainMod = "SUPER"

--------------------------------------------------
-- APPLICATIONS
--------------------------------------------------

hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd("google-chrome-stable"))
hl.bind(mainMod .. " + A", hl.dsp.exec_cmd("pwvucontrol"))
hl.bind(mainMod .. " + SHIFT + B", hl.dsp.exec_cmd("blueman-manager"))
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd("hyprlock"))
hl.bind(mainMod .. " + ESCAPE", hl.dsp.exec_cmd("kitty -e btop"))

--------------------------------------------------
-- HYPRLAND
--------------------------------------------------

hl.bind(mainMod .. " + SHIFT + R", hl.dsp.exec_cmd("hyprctl reload"))

hl.bind(mainMod .. " + SHIFT + M",
    hl.dsp.exec_cmd("wlogout --buttons-per-row 3 --column-spacing 24 --row-spacing 24")
)

--------------------------------------------------
-- WINDOW MANAGEMENT
--------------------------------------------------

hl.bind("ALT + space", hl.dsp.window.close())
hl.bind(mainMod .. " + C", hl.dsp.window.close())

hl.bind(mainMod .. " + F",
    hl.dsp.window.float({ action = "toggle" })
)

hl.bind(mainMod .. " + P",
    hl.dsp.window.pin()
)

hl.bind(mainMod .. " + J",
    hl.dsp.layout("togglesplit")
)

hl.bind(mainMod .. " + RETURN",
    hl.dsp.window.fullscreen({ action = "toggle" })
)

-- Monocle / Maximized (keeps bar and status)
hl.bind(mainMod .. " + M",
    hl.dsp.window.fullscreen({ action = "toggle", mode = "maximized" })
)

--------------------------------------------------
-- WORKSPACE NAVIGATION
--------------------------------------------------

-- Previous workspace (Arrow & Bracket)
hl.bind(mainMod .. " + left",
    hl.dsp.focus({ workspace = "-1" })
)
hl.bind(mainMod .. " + bracketleft",
    hl.dsp.focus({ workspace = "-1" })
)

-- Next workspace (Arrow & Bracket)
hl.bind(mainMod .. " + right",
    hl.dsp.focus({ workspace = "+1" })
)
hl.bind(mainMod .. " + bracketright",
    hl.dsp.focus({ workspace = "+1" })
)

-- Move active window to previous workspace (Arrow & Bracket)
hl.bind(mainMod .. " + SHIFT + left",
    hl.dsp.window.move({ workspace = "-1" })
)
hl.bind(mainMod .. " + SHIFT + bracketleft",
    hl.dsp.window.move({ workspace = "-1" })
)

-- Move active window to next workspace (Arrow & Bracket)
hl.bind(mainMod .. " + SHIFT + right",
    hl.dsp.window.move({ workspace = "+1" })
)
hl.bind(mainMod .. " + SHIFT + bracketright",
    hl.dsp.window.move({ workspace = "+1" })
)

--------------------------------------------------
-- WINDOW FOCUS
--------------------------------------------------

-- Ctrl + Alt + Arrow & Brackets
hl.bind("CTRL + ALT + left",
    hl.dsp.focus({ direction = "left" })
)
hl.bind("CTRL + ALT + bracketleft",
    hl.dsp.focus({ direction = "left" })
)

hl.bind("CTRL + ALT + right",
    hl.dsp.focus({ direction = "right" })
)
hl.bind("CTRL + ALT + bracketright",
    hl.dsp.focus({ direction = "right" })
)

hl.bind("CTRL + ALT + up",
    hl.dsp.focus({ direction = "up" })
)

hl.bind("CTRL + ALT + down",
    hl.dsp.focus({ direction = "down" })
)

--------------------------------------------------
-- MONITOR FOCUS & WINDOW MOVE
--------------------------------------------------

-- Focus primary / secondary monitor (Super + Up/Down)
hl.bind(mainMod .. " + up",
    hl.dsp.focus({ monitor = "-1" })
)

hl.bind(mainMod .. " + down",
    hl.dsp.focus({ monitor = "+1" })
)

-- Move active window to previous/next monitor
hl.bind(mainMod .. " + CTRL + left",
    hl.dsp.window.move({ monitor = "-1" })
)
hl.bind(mainMod .. " + CTRL + bracketleft",
    hl.dsp.window.move({ monitor = "-1" })
)

hl.bind(mainMod .. " + CTRL + right",
    hl.dsp.window.move({ monitor = "+1" })
)
hl.bind(mainMod .. " + CTRL + bracketright",
    hl.dsp.window.move({ monitor = "+1" })
)

hl.bind(mainMod .. " + SHIFT + up",
    hl.dsp.window.move({ monitor = "-1" })
)
hl.bind(mainMod .. " + SHIFT + down",
    hl.dsp.window.move({ monitor = "+1" })
)

--------------------------------------------------
-- WINDOW SWAP
--------------------------------------------------

-- Super + Alt + Arrow (Swap adjacent tiled windows)
hl.bind(mainMod .. " + ALT + left",
    hl.dsp.window.swap({ direction = "left" })
)

hl.bind(mainMod .. " + ALT + right",
    hl.dsp.window.swap({ direction = "right" })
)

hl.bind(mainMod .. " + ALT + up",
    hl.dsp.window.swap({ direction = "up" })
)

hl.bind(mainMod .. " + ALT + down",
    hl.dsp.window.swap({ direction = "down" })
)

--------------------------------------------------
-- WORKSPACES
--------------------------------------------------

-- Number row 1–9
for i = 1, 9 do
    hl.bind(
        mainMod .. " + " .. i,
        hl.dsp.focus({ workspace = i })
    )

    hl.bind(
        mainMod .. " + SHIFT + " .. i,
        hl.dsp.window.move({ workspace = i })
    )
end


--------------------------------------------------
-- NUMPAD WORKSPACES
--------------------------------------------------

-- NumPad 1–9 (keycodes from wev)
local numpad_codes = { 87, 88, 89, 83, 84, 85, 79, 80, 81 }

for i = 1, 9 do
    hl.bind(
        mainMod .. " + code:" .. numpad_codes[i],
        hl.dsp.focus({ workspace = i })
    )

    hl.bind(
        mainMod .. " + SHIFT + code:" .. numpad_codes[i],
        hl.dsp.window.move({ workspace = i })
    )
end

--------------------------------------------------
-- SPECIAL WORKSPACE (SCRATCHPAD)
--------------------------------------------------

hl.bind(
    mainMod .. " + S",
    hl.dsp.workspace.toggle_special("magic")
)

hl.bind(
    mainMod .. " + SHIFT + S",
    hl.dsp.window.move({ workspace = "special:magic" })
)

--------------------------------------------------
-- WORKSPACE CYCLING
--------------------------------------------------

-- Mouse wheel
hl.bind(
    mainMod .. " + mouse_down",
    hl.dsp.focus({ workspace = "+1" })
)

hl.bind(
    mainMod .. " + mouse_up",
    hl.dsp.focus({ workspace = "-1" })
)

--------------------------------------------------
-- MOUSE
--------------------------------------------------

hl.bind(
    mainMod .. " + mouse:272",
    hl.dsp.window.drag(),
    { mouse = true }
)

hl.bind(
    mainMod .. " + mouse:273",
    hl.dsp.window.resize(),
    { mouse = true }
)

--------------------------------------------------
-- CLIPBOARD
--------------------------------------------------

hl.bind(
    mainMod .. " + V",
    hl.dsp.exec_cmd("clipboard-menu.sh")
)

-- Emoji Picker (bemoji + Fuzzel + wtype)
hl.bind(
    mainMod .. " + period",
    hl.dsp.exec_cmd("emoji-picker.sh")
)

--------------------------------------------------
-- AUDIO
--------------------------------------------------

hl.bind(
    "XF86AudioRaiseVolume",
    hl.dsp.exec_cmd("volume-control.sh up"),
    { locked = true, repeating = true }
)

hl.bind(
    "XF86AudioLowerVolume",
    hl.dsp.exec_cmd("volume-control.sh down"),
    { locked = true, repeating = true }
)

hl.bind(
    "XF86AudioMute",
    hl.dsp.exec_cmd("volume-control.sh mute"),
    { locked = true }
)

hl.bind(
    "XF86AudioMicMute",
    hl.dsp.exec_cmd("volume-control.sh mic-mute"),
    { locked = true }
)

--------------------------------------------------
-- BRIGHTNESS
--------------------------------------------------

hl.bind(
    "XF86MonBrightnessUp",
    hl.dsp.exec_cmd("brightness-control.sh up"),
    { locked = true, repeating = true }
)

hl.bind(
    "XF86MonBrightnessDown",
    hl.dsp.exec_cmd("brightness-control.sh down"),
    { locked = true, repeating = true }
)

-- Night Light toggle (hyprsunset)
hl.bind(
    mainMod .. " + ALT + N",
    hl.dsp.exec_cmd("toggle-nightlight.sh toggle")
)

--------------------------------------------------
-- MEDIA KEYS
--------------------------------------------------

hl.bind(
    "XF86AudioPlay",
    hl.dsp.exec_cmd("playerctl play-pause"),
    { locked = true }
)

hl.bind(
    "XF86AudioPause",
    hl.dsp.exec_cmd("playerctl play-pause"),
    { locked = true }
)

hl.bind(
    "XF86AudioNext",
    hl.dsp.exec_cmd("playerctl next"),
    { locked = true }
)

hl.bind(
    "XF86AudioPrev",
    hl.dsp.exec_cmd("playerctl previous"),
    { locked = true }
)

--------------------------------------------------
-- SCREENSHOTS
--------------------------------------------------

-- Instant Region screenshot (with screen freeze for dropdowns/menus)
hl.bind(
    "Print",
    hl.dsp.exec_cmd("screenshot.sh region")
)

-- Entire screen
hl.bind(
    "SHIFT + Print",
    hl.dsp.exec_cmd("screenshot.sh screen")
)

-- Delayed region screenshot (3 seconds timer)
hl.bind(
    "CTRL + Print",
    hl.dsp.exec_cmd("screenshot.sh delay 3")
)
