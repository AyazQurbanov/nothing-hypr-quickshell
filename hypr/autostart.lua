-- Session autostart hooks on Hyprland startup.
-- No competing bar or notification daemons (waybar/dunst/swaync/mako) are spawned here.

hl.on("hyprland.start", function()
  -- Export Wayland session variables to systemd user services and D-Bus portals
  hl.exec_cmd(
    "dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE QT_QPA_PLATFORM"
  )

  -- Polkit authentication agent (EndeavourOS / Arch hyprpolkitagent)
  hl.exec_cmd("systemctl --user start hyprpolkitagent || hyprpolkitagent")

  -- Wayland clipboard history watchers (text + images)
  hl.exec_cmd("wl-paste --type text --watch cliphist store")
  hl.exec_cmd("wl-paste --type image --watch cliphist store")

  -- Launch the Nothing OS Quickshell shell (top bar, OSD, notifications, launcher, wallpaper, lock)
  hl.exec_cmd("qs -c nothing")
end)
