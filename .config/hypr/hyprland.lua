-- Converted from the .conf files next to this one, which Hyprland 0.57 no longer reads.
-- Wiki: https://wiki.hypr.land/configuring/

---- Look ----
hl.config({
    general = {
        border_size = 2,
    },
    decoration = {
        rounding       = 5,
        rounding_power = 4.0,
    },
    misc = {
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
    },
})

---- Monitor ----
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = 1,
    bitdepth = 8,
})
hl.config({
    xwayland = {
        force_zero_scaling = true,
    },
})

---- Environment ----
hl.env("GDK_SCALE", "1")
hl.env("GDK_DPI_SCALE", "1")
hl.env("QT_QPA_PLATFORM", "wayland")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct") -- for Qt apps

---- Input ----
hl.config({
    input = {
        -- Press Super+Spacebar to switch between us and es layout
        kb_layout  = "us, es",
        kb_options = "grp:win_space_toggle",

        touchpad = {
            natural_scroll       = true,
            clickfinger_behavior = true,
        },
        touchdevice = {
            enabled = false,
        },
    },
})

---- Autostart ----
hl.on("hyprland.start", function()
    hl.exec_cmd("ags run")
    hl.exec_cmd("firefox")
    hl.exec_cmd("swaybg -i ~/media/images/wallpapers/skeleton.png")

    -- Fix discord screensharing
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
    hl.exec_cmd("systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
    hl.exec_cmd("systemctl --user start hyprland-session.target")

    -- Force dark theme
    -- For GTK4 apps
    hl.exec_cmd([[gsettings set org.gnome.desktop.interface color-scheme "prefer-dark"]])
    -- For GTK3 apps (needs adw-gtk-theme)
    hl.exec_cmd([[gsettings set org.gnome.desktop.interface gtk-theme "adw-gtk3"]])
    -- For KDE apps: qt5ct qt6ct kvantum breeze-icons, then set the dark theme there
end)

---- Keybindings ----
local mainMod = "SUPER" -- Sets "Windows" key as main modifier

-- Basic keybindings
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd("kitty"))
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd("kitty zsh -ic 'y; exec zsh'"))
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd("firefox"))
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
-- Was "tofi-drun | xargs hyprctl dispatch exec --"; hyprctl dispatch now only takes Lua.
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd([[sh -c "$(tofi-drun)"]]))
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen())

-- Screenshot
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd([[grim -g "$(slurp)" - | wl-copy]]))

-- Move focus with mainMod + arrow keys
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
    local key = i % 10 -- workspace 10 is on key 0
    hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Laptop multimedia keys for volume and LCD brightness
local held = { locked = true, repeating = true }
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"), held)
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), held)
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), held)
hl.bind("XF86AudioMicMute",      hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), held)
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl s 1%+"), held)
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl s 1%-"), held)

-- Requires playerctl
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })
