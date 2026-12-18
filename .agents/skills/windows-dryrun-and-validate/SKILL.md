---
name: windows-dryrun-and-validate
description: >-
  Use when building or validating this Linux Hyprland + Quickshell project on
  Windows (dry-run / "пристрелка"): creating the interactive HTML/CSS visual
  preview synced to theme/tokens.json, running static checks for LF/BOM/Lua/QML/
  JSON/TOML/secrets, or designing the safe EndeavourOS install.sh script.
---

# Windows Dry-Run & Validation Skill

This machine runs **Windows 11 / PowerShell 5.1** with `git`, `gh`, `python` (3.13), `node`, and `wsl` — **without** `hyprctl`, `quickshell`, `qmllint`, `qml6`, `shellcheck`, or `pwsh`. Use static validation + an interactive browser preview to achieve maximum confidence before installing EndeavourOS.

## 1. Interactive Visual Preview (`preview/index.html`)

Because Quickshell cannot run natively on Windows, build a **zero-dependency, offline-friendly** interactive prototype in `preview/index.html` (plus `preview/styles.css` + `preview/app.js` or inline self-contained file) that visually tests the **exact** `theme/tokens.json` design system:

- **Live token parity:** read/embed `theme/tokens.json` values (prefer a tiny generator script `scripts/sync_tokens.py` that reads `theme/tokens.json` and emits `hypr/colors.lua`, `quickshell/nothing/theme/TokensData.js`, `kitty/nothing.conf`, and `preview/tokens.css` — 100% single source of truth!).
- **Interactive surfaces to switch/toggle:**
  - Floating Top Bar (clickable workspaces `01`–`09`, `RU`/`EN` toggle, urgent red dot)
  - Control Center drawer (Wi-Fi, BT, DND, Caffeine, Dark/Light Nothing theme toggle, Glyph volume/brightness sliders, MPRIS media card, CPU/RAM tiles)
  - App Launcher modal (`SUPER+Space` simulated search across EN & **RU** apps, keyboard arrows + Enter/Esc)
  - Notification toasts (normal + critical red-dot card + dismiss)
  - Bottom OSD pill (volume/brightness/mic-mute/layout)
  - Lockscreen overlay (`23` / `46` stacked dot-matrix clock + mock password dots)
- **Cyrillic Stress Test:** include a toggle or sample Russian notification & app label (e.g., `Telegram · Новое сообщение`, `Настройки системы`, `Терминал`) to verify fonts fall back cleanly with **zero tofu boxes**!
- **Font preview:** load `Doto`, `Inter`, and `JetBrains Mono` from local fallback or optional Google Fonts link while keeping offline system fallbacks crisp.

## 2. Static Validation Gate (`validate_dotfiles.py`)

Run after every major phase and **before** committing:

```powershell
python .agents/skills/windows-dryrun-and-validate/scripts/validate_dotfiles.py
```

Pass `--strict` to fail on warnings too (recommended right before GitHub publish).

What it verifies automatically (stdlib Python 3.13, zero extra deps):
1. **Encoding & Line Endings:** UTF-8 validity, **no BOM** (`EF BB BF`), **LF-only** on all Linux/Hyprland/Quickshell/shell/config files.
2. **Structured Configs:** valid `json` and `toml` syntax.
3. **Lua Sanity (`.lua`):** balanced delimiters & block keywords (`function`/`if`/`for`/`while`/`repeat`/`do` vs `end`/`until`) ignoring strings and comments; flags accidental legacy `hyprlang` lines (`bind =`, `windowrulev2`, `exec-once`).
4. **QML Sanity (`.qml`):** balanced `{}`/`()`/`[]` ignoring strings and comments; flags legacy Qt5 `QtGraphicalEffects`; warns on hardcoded `#RRGGBB` colors outside theme/token/preview files.
5. **Hyprland Legacy Trap Check:** flags `windowrulev2`, `workspace_swipe =`, `first_launch_animation`, `ignore_window` in `.conf`/`.lua` runtime files.
6. **Portability & Secrets:** flags hardcoded `/home/<user>` or `C:\Users\` in Linux runtime configs; scans all files for leaked token/key patterns (`ghp_`, `gho_`, `github_pat_`, `AKIA`, private keys).
7. **Shell Scripts (`.sh`):** requires `#!` shebang, warns if missing `set -euo pipefail`, and checks `git ls-files --stage` mode `100755` once tracked.

## 3. Token Sync Script (Recommended Deliverable)

Create `scripts/sync_tokens.py` (Python 3 stdlib, LF output, UTF-8 no BOM) that takes `theme/tokens.json` and regenerates:
- `hypr/colors.lua`
- `quickshell/nothing/theme/Tokens.json` (or `Tokens.js` / `Theme.qml` defaults)
- `preview/tokens.css`
- `kitty/nothing.conf` (or chosen terminal theme)

Support `--check` mode so CI or a pre-commit check confirms generated files match `theme/tokens.json`!

## 4. Safe EndeavourOS Installer (`install.sh`)

When authoring `install.sh` for future execution on EndeavourOS:
- **Never** run destructive `rm -rf ~/.config/...`!
- Support flags: `--dry-run` (prints every action without changing files), `--install-packages` (opt-in `pacman`/`yay` step with confirmation), `--symlink` (default: link from repo into `~/.config/`), `--backup` (default: timestamped `~/.config/.backup-nothing-<timestamp>/`), `--no-dm` (never switch display manager silently).
- Verify `hyprctl version` on Linux and warn if `< 0.55` (Lua API availability).
- Include `uninstall.sh` or restore instructions referencing the timestamped backup dir.
- Add a clean `docs/ENDEAVOUROS_BRINGUP.md` post-install checklist (first boot via `start-hyprland`, checking `qs -c nothing`, running `qmllint`, `luac -p hypr/*.lua`, `shellcheck *.sh`, NVIDIA toggle, monitor names via `hyprctl monitors`, font check via `fc-list`).

## 5. PowerShell 5.1 Rules on This Host

- No `&&` or `||` — use `;` and check `$LASTEXITCODE`.
- No `rm -rf`, `grep`, `head`, `tail` — use PowerShell cmdlets (`Remove-Item`, `Select-String`, `Get-Content`).
- Quote paths containing spaces (`"c:\Users\Pipistrello\Documents\Quickshell nothing"`).
