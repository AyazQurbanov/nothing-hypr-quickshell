#!/usr/bin/env bash
set -euo pipefail

# Safe EndeavourOS / Arch Linux installer for Nothing OS Hyprland + Quickshell dotfiles.
# Features:
#   - Supports --dry-run (prints every planned action without touching disk)
#   - Creates timestamped backups before replacing any existing ~/.config/* target
#   - Never runs destructive rm -rf on user config directories
#   - Never switches Display Manager silently (--no-dm enforced by default)

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="${CONFIG_HOME}/.backup-nothing-${STAMP}"

DRY_RUN=false
INSTALL_MODE="symlink"
DO_BACKUP=true
INSTALL_PACKAGES=false
NO_DM=true
AUTO_YES=false

usage() {
  cat <<'EOF'
Usage: ./install.sh [OPTIONS]

Options:
  --dry-run           Show every action without modifying files or packages
  --symlink           Link configs from this repo into ~/.config (default)
  --copy              Copy configs into ~/.config instead of symlinking
  --backup            Back up existing targets to ~/.config/.backup-nothing-<timestamp> (default)
  --no-backup         Skip backup of existing targets (still never runs rm -rf on dirs)
  --install-packages  Opt-in installation of packages/pacman.txt (and optional AUR)
  --no-dm             Do not touch Display Manager services (default, always safe)
  --yes               Skip interactive confirmation prompts
  -h, --help          Show this help message
EOF
}

log_info() { printf '[INFO] %s\n' "$*"; }
log_warn() { printf '[WARN] %s\n' "$*" >&2; }
log_plan() { printf '[DRY-RUN] %s\n' "$*"; }

parse_args() {
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --dry-run)          DRY_RUN=true ;;
      --symlink)          INSTALL_MODE="symlink" ;;
      --copy)             INSTALL_MODE="copy" ;;
      --backup)           DO_BACKUP=true ;;
      --no-backup)        DO_BACKUP=false ;;
      --install-packages) INSTALL_PACKAGES=true ;;
      --no-dm)            NO_DM=true ;;
      --yes)              AUTO_YES=true ;;
      -h|--help)          usage; exit 0 ;;
      *)
        printf 'Unknown option: %s\n' "$1" >&2
        usage >&2
        exit 2
        ;;
    esac
    shift
  done
}

run_cmd() {
  if [[ "$DRY_RUN" == "true" ]]; then
    log_plan "$*"
  else
    "$@"
  fi
}

check_environment() {
  if command -v python3 >/dev/null 2>&1 && [[ -f "$SCRIPT_DIR/scripts/sync_tokens.py" ]]; then
    if ! python3 "$SCRIPT_DIR/scripts/sync_tokens.py" --check >/dev/null 2>&1; then
      log_warn "Generated token files appear out of sync. Run: python3 scripts/sync_tokens.py"
    else
      log_info "Token parity verified (theme/tokens.json -> generated targets)."
    fi
  fi

  if command -v hyprctl >/dev/null 2>&1; then
    local ver_line major minor
    ver_line="$(hyprctl version 2>/dev/null | head -n 1 || true)"
    log_info "Detected Hyprland: ${ver_line:-unknown}"
    if [[ "$ver_line" =~ ([0-9]+)\.([0-9]+) ]]; then
      major="${BASH_REMATCH[1]}"
      minor="${BASH_REMATCH[2]}"
      if (( major == 0 && minor < 55 )); then
        log_warn "Hyprland ${major}.${minor} is older than 0.55! Native hyprland.lua requires 0.55+."
        log_warn "Update Hyprland first (sudo pacman -Syu hyprland) before launching."
      fi
    fi
  else
    log_warn "hyprctl not found in PATH (expected on Windows/pre-install dry-run)."
  fi

  if command -v qs >/dev/null 2>&1; then
    log_info "Detected Quickshell CLI: $(command -v qs)"
  else
    log_warn "qs (Quickshell) not found in PATH yet. Install via --install-packages or pacman."
  fi

  if [[ "$NO_DM" == "true" ]]; then
    log_info "Display Manager policy: untouched (--no-dm)."
  fi
}

read_pkg_list() {
  local file="$1"
  grep -Ev '^\s*(#|$)' "$file" || true
}

install_packages() {
  local pacman_file="$SCRIPT_DIR/packages/pacman.txt"
  local aur_file="$SCRIPT_DIR/packages/aur.txt"

  if [[ ! -f "$pacman_file" ]]; then
    log_warn "Missing $pacman_file — skipping package install."
    return
  fi

  mapfile -t pacman_pkgs < <(read_pkg_list "$pacman_file")
  mapfile -t aur_pkgs < <(read_pkg_list "$aur_file")

  log_info "Official packages (${#pacman_pkgs[@]}): ${pacman_pkgs[*]}"
  log_info "AUR packages (${#aur_pkgs[@]}): ${aur_pkgs[*]:-none}"

  if [[ "$DRY_RUN" == "true" ]]; then
    log_plan "sudo pacman -S --needed ${pacman_pkgs[*]}"
    if (( ${#aur_pkgs[@]} > 0 )); then
      log_plan "yay -S --needed ${aur_pkgs[*]}"
    fi
    return
  fi

  if [[ "$AUTO_YES" != "true" ]]; then
    read -r -p "Install these packages now with pacman/yay? [y/N] " reply
    if [[ ! "$reply" =~ ^[Yy]$ ]]; then
      log_info "Skipped package installation."
      return
    fi
  fi

  if command -v pacman >/dev/null 2>&1; then
    sudo pacman -S --needed "${pacman_pkgs[@]}"
  else
    log_warn "pacman not found — cannot install official packages."
  fi

  if (( ${#aur_pkgs[@]} > 0 )); then
    if command -v yay >/dev/null 2>&1; then
      yay -S --needed "${aur_pkgs[@]}"
    elif command -v paru >/dev/null 2>&1; then
      paru -S --needed "${aur_pkgs[@]}"
    else
      log_warn "Neither yay nor paru found; install AUR packages manually (ttf-doto, helium-browser-bin, ayugram-desktop-bin)."
    fi
  fi
}

backup_existing() {
  local dest="$1"
  local rel_name="$2"

  if [[ ! -e "$dest" && ! -L "$dest" ]]; then
    return 0
  fi

  # If already symlinked to the exact desired source, nothing to back up
  if [[ -L "$dest" && "$INSTALL_MODE" == "symlink" ]]; then
    local current_target
    current_target="$(readlink -f "$dest" 2>/dev/null || readlink "$dest" || true)"
    local expected_src="$3"
    if [[ "$current_target" == "$expected_src" ]]; then
      log_info "Already linked: $dest -> $expected_src"
      return 1
    fi
  fi

  if [[ "$DO_BACKUP" == "true" ]]; then
    local backup_target="$BACKUP_DIR/$rel_name"
    run_cmd mkdir -p "$(dirname "$backup_target")"
    run_cmd mv "$dest" "$backup_target"
    log_info "Backed up existing $dest -> $backup_target"
  else
    if [[ -L "$dest" ]]; then
      run_cmd rm "$dest"
    else
      log_warn "Refusing to delete non-symlink $dest with --no-backup; move it manually or re-run with --backup."
      exit 1
    fi
  fi
  return 0
}

deploy_target() {
  local src_rel="$1"
  local dest_rel="$2"
  local src="$SCRIPT_DIR/$src_rel"
  local dest="$CONFIG_HOME/$dest_rel"

  if [[ ! -e "$src" ]]; then
    log_warn "Source missing: $src"
    exit 1
  fi

  run_cmd mkdir -p "$(dirname "$dest")"

  if ! backup_existing "$dest" "$dest_rel" "$src"; then
    return
  fi

  if [[ "$INSTALL_MODE" == "symlink" ]]; then
    run_cmd ln -s "$src" "$dest"
    log_info "Linked $dest -> $src"
  else
    run_cmd cp -a "$src" "$dest"
    log_info "Copied $src -> $dest"
  fi
}

main() {
  parse_args "$@"

  log_info "Nothing OS Dotfiles Installer (mode=${INSTALL_MODE}, dry_run=${DRY_RUN}, backup=${DO_BACKUP})"
  log_info "Repository: $SCRIPT_DIR"
  log_info "Target config dir: $CONFIG_HOME"

  check_environment

  if [[ "$INSTALL_PACKAGES" == "true" ]]; then
    install_packages
  fi

  deploy_target "hypr" "hypr"
  deploy_target "quickshell/nothing" "quickshell/nothing"
  deploy_target "kitty" "kitty"
  deploy_target "scripts/nothing-ctl.sh" "nothing/scripts/nothing-ctl.sh"

  if [[ -f "$SCRIPT_DIR/scripts/nothing-ctl.sh" ]]; then
    run_cmd chmod +x "$SCRIPT_DIR/scripts/nothing-ctl.sh"
  fi

  if [[ "$DRY_RUN" == "true" ]]; then
    log_info "Dry-run complete. No files were modified."
  else
    log_info "Install complete!"
    if [[ -d "$BACKUP_DIR" ]]; then
      log_info "Previous configs saved in: $BACKUP_DIR"
    fi
    log_info "Next step: review docs/ENDEAVOUROS_BRINGUP.md and start via 'start-hyprland'."
  fi
}

main "$@"
