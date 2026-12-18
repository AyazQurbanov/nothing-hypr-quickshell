# EndeavourOS Package Manifest (Hyprland + Quickshell, Nothing OS)

> **Verify availability on Arch/AUR before executing** during live EndeavourOS install (`pacman -Si <pkg>` / `yay -Si <pkg>`). Keep `packages/pacman.txt` and `packages/aur.txt` cleanly separated in the generated repo.

## 1. Core Wayland & Hyprland (`pacman`)

- `hyprland` — Wayland compositor (0.55+/0.56+ Lua config)
- `hyprland-guiutils` — helper UI utilities for modern Hyprland
- `xdg-desktop-portal-hyprland` — screen sharing, global shortcuts, file pickers
- `xdg-desktop-portal-gtk` — fallback GTK portal
- `hyprpolkitagent` — Polkit authentication agent
- `hyprpaper` or `swww` (optional — Quickshell itself can also render wallpaper layer!)
- `hypridle` / `hyprlock` — optional native fallback for idle & lockscreen

## 2. Quickshell & Qt6 Stack (`pacman` / AUR)

- `quickshell` (Arch `extra` repo — stable) **or** `quickshell-git` (AUR — only if bleeding-edge features needed; pick one!)
- `qt6-declarative` — QML engine (`qmllint`, `qml6`)
- `qt6-svg` — SVG icon & dot-matrix rendering
- `qt6-wayland` — Wayland QPA platform plugin
- `qt6-5compat` — avoid relying on deprecated Qt5 compat effects unless strictly necessary
- `qt6-multimedia` — optional (sounds / subtle Nothing-style UI clicks if desired)
- `qt6ct` — Qt6 theming utility

## 3. Desktop Daemons & Utilities (`pacman`)

- `pipewire`, `wireplumber`, `pipewire-pulse`, `pipewire-alsa` — audio (usually pre-installed on EndeavourOS)
- `playerctl` — MPRIS fallback CLI
- `brightnessctl` — laptop backlight control
- `upower` — battery & power reporting (required by `Quickshell.Services.UPower`)
- `power-profiles-daemon` — performance/balanced/power-saver (if supported by hardware)
- `networkmanager`, `nm-connection-editor` — Wi-Fi & Ethernet (EndeavourOS default)
- `bluez`, `bluez-utils` — Bluetooth (`bluetoothctl`)
- `wl-clipboard`, `cliphist` — Wayland clipboard & history
- `grim`, `slurp`, `satty` — screenshots & annotation
- `jq`, `curl`, `python` — tiny helper utilities for shell scripts
- `pavucontrol` — optional audio mixer GUI (floating rule)

## 4. Terminal, File Manager & Polish (`pacman`)

- `kitty` (fast, crisp, full Cyrillic, easy monochrome theme) — or `ghostty` / `foot`
- `thunar` (or `yazi` TUI) — lightweight file manager
- `fish` or `zsh` + `starship` (optional minimal monochrome prompt)
- `fastfetch` (optional Nothing-styled monochrome fetch)
- `adw-gtk-theme`, `nwg-look` (optional GTK3/4 dark monochrome sync)

## 5. Fonts — Cyrillic-Safe Strategy (`pacman` / AUR)

| Font | Role | Cyrillic | Source |
| :--- | :--- | :---: | :--- |
| `Inter` | Primary UI body/titles | Yes | `pacman -S inter-font` |
| `JetBrains Mono Nerd Font` | Micro-labels, keybinds, terminal, icons | Yes | `pacman -S ttf-jetbrains-mono-nerd` |
| `Noto Sans` / `Noto Fonts` | Universal fallback | Yes | `pacman -S noto-fonts noto-fonts-emoji` |
| `Doto` | Latin/digit dot-matrix clocks & KPIs ONLY | **No** | AUR (`ttf-doto` / check availability) or OFL download from Google Fonts into `~/.local/share/fonts/` |

> **Licensing note:** Never commit proprietary Nothing `NDot` / `NType82` font files to a public GitHub repository. Use open-source `Doto` (OFL) + `Inter` (OFL) + `JetBrains Mono` (OFL), and let the user optionally drop local fonts into `~/.local/share/fonts/` with zero repo changes.

## 6. Display Manager (Optional)

- `ly` (minimal monochrome TUI login manager — fits Nothing OS well!) or keep EndeavourOS default `sddm` with a minimal dark theme.
- **Note:** Only enable/switch display manager explicitly with user confirmation — never auto-switch DM in a silent install script!
