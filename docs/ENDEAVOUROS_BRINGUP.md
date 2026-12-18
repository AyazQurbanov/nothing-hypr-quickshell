# EndeavourOS Bring-Up & Verification Checklist

Follow this runbook on your first real Linux boot after cloning this repository on **EndeavourOS (Arch Linux, Wayland)**.

---

## 1. Pre-Flight Version Check

Verify Hyprland supports native Lua configuration (`0.55+`) and Quickshell is installed:

```bash
hyprctl version | head -n 3
qs --version || quickshell --version
```

- If Hyprland is older than `0.55`, update your system first (`sudo pacman -Syu`).
- Remember: once `~/.config/hypr/hyprland.lua` exists, Hyprland ignores `hyprland.conf`.

---

## 2. Native Linux Linter Gate

Before launching the desktop, run all native Linux linters alongside the repo's own validators:

```bash
# Token parity & cross-platform static validator
python3 scripts/sync_tokens.py --check
python3 .agents/skills/windows-dryrun-and-validate/scripts/validate_dotfiles.py --strict

# Native Lua syntax check
luac -p hypr/*.lua

# Native Qt6 QML lint (provided by qt6-declarative)
find quickshell/nothing -name '*.qml' -print0 | xargs -0 qmllint

# Native Bash script lint (optional: sudo pacman -S shellcheck)
shellcheck install.sh uninstall.sh scripts/nothing-ctl.sh
```

---

## 3. Safe Installation (Dry-Run First)

```bash
# Inspect every symlink and backup path without touching ~/.config
./install.sh --dry-run

# Install official + optional AUR packages and symlink configs with timestamped backup
./install.sh --install-packages
```

Notes:
- Existing `~/.config/hypr`, `~/.config/quickshell/nothing`, and `~/.config/kitty` are moved safely to `~/.config/.backup-nothing-<YYYYMMDD-HHMMSS>/`.
- Display managers (`sddm` / `ly`) are **never** touched automatically (`--no-dm`).
- Enable Bluetooth / Power Profiles daemons if needed:

```bash
sudo systemctl enable --now bluetooth.service
sudo systemctl enable --now power-profiles-daemon.service
```

---

## 4. Font Verification (Cyrillic Safety)

Confirm open-source OFL fonts are indexed by Fontconfig:

```bash
fc-cache -fv
fc-list : family | grep -iE 'doto|inter|jetbrains|noto' | sort -u
```

Expected:
- `Inter` — Russian & English UI body, notifications, launcher
- `JetBrains Mono` — micro-labels, keybind hints, Kitty terminal (full Cyrillic)
- `Doto` — Latin & numeric dot-matrix clocks/KPIs ONLY (`DotMatrixText.qml` automatically avoids `Doto` whenever Cyrillic `/[\u0400-\u04FF]/` appears)

If `ttf-doto` is unavailable in AUR, download the official **OFL** `Doto` `.ttf` from Google Fonts and drop it into `~/.local/share/fonts/`, then run `fc-cache -fv`. Do **not** commit proprietary `NDot` or `NType` fonts into Git.

---

## 5. Monitors & Machine-Local Overrides

`hypr/monitors.lua` ships a universal safe fallback (`output = ""`, `mode = "preferred"`, `position = "auto"`, `scale = 1`).
Once inside Hyprland, inspect your real output names:

```bash
hyprctl monitors
```

Create a gitignored local override file `~/.config/hypr/local.lua` (automatically loaded by `hypr/hyprland.lua`) with your exact displays, e.g.:

```lua
hl.monitor({
  output = "DP-1",
  mode = "2560x1440@165",
  position = "0x0",
  scale = 1,
})
```

---

## 6. GPU & NVIDIA Safety Check

`hypr/env.lua` automatically checks `/proc/driver/nvidia/version` and only sets `LIBVA_DRIVER_NAME=nvidia`, `GBM_BACKEND=nvidia-drm`, `__GLX_VENDOR_LIBRARY_NAME=nvidia`, and `NVD_BACKEND=direct` when the proprietary NVIDIA driver is active.

- AMD / Intel laptops and desktops boot cleanly without edits.
- To force NVIDIA variables off or on manually, edit `local NVIDIA_MODE = "auto"` in `hypr/env.lua` (`"off"` / `"on"`).

---

## 7. First Boot & Quickshell Live Diagnostics

Start Hyprland from TTY using the modern wrapper:

```bash
start-hyprland
```

Test Quickshell IPC endpoints from Kitty (`SUPER + Enter`):

```bash
qs -c nothing ipc call controlCenter toggle
qs -c nothing ipc call launcher toggle
qs -c nothing ipc call wallpaper toggle
qs -c nothing ipc call wallpaper next
qs -c nothing ipc call theme toggle
qs -c nothing ipc call notifications testNormal
qs -c nothing ipc call notifications testCritical
qs -c nothing ipc call osd showVolume 72 false
qs -c nothing ipc call cheatsheet toggle
```

To test the UI with simulated laptop/media/notification data on a bare desktop:

```bash
NOTHING_MOCK=1 qs -c nothing
```

Verify layer namespaces match `hypr/rules.lua`:

```bash
hyprctl layers
```

---

## 8. Lockscreen & PAM Check

`SUPER + L` calls `scripts/nothing-ctl.sh lock`, which triggers `qs -c nothing ipc call lock lock` (`WlSessionLock` + `PamContext` using `/etc/pam.d/login`) and falls back to `hyprlock` (`hypr/hyprlock.conf`) if Quickshell does not respond.

- Before relying on `WlSessionLock` daily, test unlocking once from a running session (keep a second TTY `Ctrl+Alt+F3` available in case `/etc/pam.d/login` needs a different PAM service name like `system-auth` on your EndeavourOS install).
- To change PAM service, update `config: "login"` in `quickshell/nothing/modules/lockscreen/LockView.qml`.

---

## 9. Clean Rollback / Uninstall

To remove repository symlinks and restore your timestamped backup:

```bash
ls -la ~/.config/.backup-nothing-*
./uninstall.sh --dry-run --restore ~/.config/.backup-nothing-<TIMESTAMP>
./uninstall.sh --restore ~/.config/.backup-nothing-<TIMESTAMP>
```
