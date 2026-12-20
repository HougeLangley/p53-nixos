hl.on("hyprland.start", function()
    hl.exec_cmd("/run/current-system/sw/libexec/polkit-gnome-authentication-agent-1")
    hl.exec_cmd("fcitx5 -d --replace")
    hl.exec_cmd("gammastep -l 25.04:102.71")
    hl.exec_cmd("clash-verge")
    hl.exec_cmd("xrdb -merge /home/hougelangley/.Xresources")
    hl.exec_cmd("systemctl --user start hyprland-session.target")
end)

hl.monitor({
    output   = "eDP-1",
    mode     = "1920x1080@60",
    position = "0x0",
    scale    = 1.25,
})

hl.monitor({
    output   = "HDMI-A-1",
    mode     = "1920x1080@60",
    position = "0x0",
    scale    = 1,
    mirror   = "eDP-1",
})

hl.config({
    input = {
        accel_profile = "flat",
        sensitivity   = 0.6,
    },
    xwayland = {
        force_zero_scaling = true,
    },
})
