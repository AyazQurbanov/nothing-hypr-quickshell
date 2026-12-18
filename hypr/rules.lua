-- Modern Hyprland Lua window rules and layer rules for Quickshell and desktop utilities.

-- Prevent unwanted client-forced maximize events
hl.window_rule({
  name = "suppress-maximize",
  match = { class = ".*" },
  suppress_event = "maximize",
})

-- Floating desktop utilities (centered)
local floating_classes = {
  { name = "float-pavucontrol", class = "^org\\.pulseaudio\\.pavucontrol$" },
  { name = "float-nm-editor", class = "^nm-connection-editor$" },
  { name = "float-blueman", class = "^blueman-manager$" },
  { name = "float-polkit-hypr", class = "^hyprpolkitagent$" },
  { name = "float-portal-gtk", class = "^xdg-desktop-portal-gtk$" },
  { name = "float-qt6ct", class = "^qt6ct$" },
  { name = "float-nwg-look", class = "^nwg-look$" },
  { name = "float-satty", class = "^com\\.gabm\\.satty$" },
}

for _, entry in ipairs(floating_classes) do
  hl.window_rule({
    name = entry.name,
    match = { class = entry.class },
    float = true,
    center = true,
  })
end

-- Picture-in-Picture (EN + RU titles)
hl.window_rule({
  name = "pip-floating",
  match = { title = "^(Picture-in-Picture|Картинка в картинке)$" },
  float = true,
  pin = true,
})

-- Quickshell layer surfaces (solid OLED monochrome, zero background blur haze)
local quickshell_layers = {
  { name = "qs-wallpaper", namespace = "^nothing-wallpaper$", no_anim = true },
  { name = "qs-wallpaper-picker", namespace = "^nothing-wallpaper-picker$", no_anim = false },
  { name = "qs-bar", namespace = "^nothing-bar$", no_anim = false },
  { name = "qs-control-center", namespace = "^nothing-control-center$", no_anim = false },
  { name = "qs-launcher", namespace = "^nothing-launcher$", no_anim = false },
  { name = "qs-notifications", namespace = "^nothing-notifications$", no_anim = false },
  { name = "qs-osd", namespace = "^nothing-osd$", no_anim = true },
  { name = "qs-cheatsheet", namespace = "^nothing-cheatsheet$", no_anim = false },
}

for _, layer in ipairs(quickshell_layers) do
  hl.layer_rule({
    name = layer.name,
    match = { namespace = layer.namespace },
    blur = false,
    no_anim = layer.no_anim,
  })
end
