------------------
---- WORKSPACES --
------------------

-- Laptop display: workspaces 1–5
for i = 1, 5 do
    hl.workspace_rule({
        workspace = tostring(i),
        monitor = "eDP-1",
        persistent = true,
    })
end

-- External display: workspaces 6–9 (mapped to HDMI-A-1)
for i = 6, 9 do
    hl.workspace_rule({
        workspace = tostring(i),
        monitor = "HDMI-A-1",
        default = (i == 6),
        persistent = true,
    })
end
