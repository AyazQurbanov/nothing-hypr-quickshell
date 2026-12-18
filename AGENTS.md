# Workspace Rules — Hyprland + Quickshell (Nothing OS Edition)

## Project Context
- **Target OS:** EndeavourOS (Arch Linux, Wayland) with **Hyprland (0.55+/0.56+ Lua API `hyprland.lua`)** and **Quickshell (Qt6 / QML)**.
- **Authoring Environment:** **Windows 11 / PowerShell 5.1** as a **dry-run ("пристрелка")** before migrating to EndeavourOS. Never assume Linux runtime binaries (`hyprctl`, `quickshell`, `qmllint`, `qml6`, `shellcheck`, `pactl`, `nmcli`) exist here.
- **Design Direction:** Authentic **Nothing OS 3/4** aesthetic — OLED monochrome, hairline 1px borders, dot-matrix micro-displays, pill/capsule geometry, Glyph-style progress indicators, restrained Nothing Red (`#D71921`) accent. **No** generic glassmorphism, neon purple/cyan gradients, or blurry cyberpunk slop.
- **Languages:** Bilingual **English + Russian (`us,ru`)**. Check Cyrillic glyph coverage before picking any display font.

## Non-Negotiable Technical Guardrails
1. **Single Source of Truth:** Define all palette, radii, spacing, typography, and motion tokens once in `theme/tokens.json` (seed from `.agents/skills/nothing-os-design/references/tokens.example.json`). Generate or sync Quickshell `Theme.qml`, Hyprland `colors.lua`, terminal/launcher configs, and `preview/index.html` from it — never scatter magic hex values across components.
2. **Modern Hyprland Syntax Only:** Write modular `hypr/hyprland.lua` (`hl.config`, `hl.bind`, `hl.dsp`, `hl.window_rule`, `hl.layer_rule`, `hl.monitor`, `hl.env`, `hl.on("hyprland.start", ...)`). Do **not** generate deprecated `windowrulev2`, `workspace_swipe =`, or mixed `.conf` + `.lua` files (`hyprland.lua` completely ignores `hyprland.conf`). Always check live Hyprland docs when uncertain about a field name.
3. **Cross-Platform Hygiene (Windows -> Linux):**
   - Save every Linux-bound file as **UTF-8 without BOM** with **LF (`\n`)** line endings.
   - Never hardcode `/home/<user>` or `C:\Users\...` inside runtime configs; use `$HOME`, `XDG_CONFIG_HOME`, `Quickshell.env("HOME")`, or relative paths.
   - Every shell script starts with `#!/usr/bin/env bash` (or `#!/bin/sh`), uses `set -euo pipefail`, and marks executable via `git update-index --chmod=+x` before commit.
   - Any installer script (`install.sh`) defaults to **safe dry-run** or supports `--dry-run`, makes timestamped backups before replacing `~/.config/*`, and refuses to blindly overwrite personal files.
4. **PowerShell 5.1 Compatibility:** When running shell commands on this host, avoid `&&`/`||` chaining and POSIX utilities (`rm -rf`, `grep`, `head`); use `;` + `$LASTEXITCODE` and PowerShell cmdlets.
5. **Skill Activation:** Load the matching skill under `.agents/skills/` before working in its domain:
   - `nothing-os-design` — palette, typography, dot-matrix geometry, motion, visual preview critique
   - `hyprland-endeavouros` — Lua config, keybinds, rules, EndeavourOS Arch packages, GPU/laptop/RU-EN setup
   - `quickshell-qml-architect` — `ShellRoot`, `PanelWindow`, `WlrLayershell`, services, mock data mode, QML hygiene
   - `windows-dryrun-and-validate` — HTML interactive preview, static validator, safe EndeavourOS installer
   - `github-dotfiles-publish` — git identity, LF/chmod checks, secret scan, `gh` publish under `AyazQurbanov`
6. **Verification Gate:** Before claiming work done or committing, run:
   `python .agents/skills/windows-dryrun-and-validate/scripts/validate_dotfiles.py`
   Fix every reported error (BOM, CRLF, JSON/TOML, Lua/QML balance, secrets, hardcoded paths, legacy Hyprland traps).
7. **GitHub Safety:** Authenticated `gh` account is `AyazQurbanov` (HTTPS). Always ask before creating a new GitHub repo (confirm name and `public`/`private` visibility) or pushing to a new remote; never force-push, never commit tokens/secrets, and verify `git config user.name` / `user.email` before committing.

## Quality Bar (Gemini 4 Neon — Extra High)
- Think deeply before coding: confirm architecture, file map, and token contract first.
- Verify uncertain Hyprland Lua or Quickshell API fields against official docs instead of guessing.
- Self-critique every component for **visual restraint**, **legibility (especially Cyrillic)**, **keyboard accessibility**, **multi-monitor safety**, and **graceful fallback when daemons/services are absent** (e.g., desktop without battery, no Bluetooth adapter, no MPRIS player).
