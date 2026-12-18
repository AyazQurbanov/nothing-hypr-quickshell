#!/usr/bin/env bash
set -euo pipefail

# Safe uninstaller for Nothing OS Hyprland + Quickshell dotfiles.
# Only removes symlinks pointing inside this repository; optionally restores a backup directory.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"

DRY_RUN=false
RESTORE_DIR=""

usage() {
  cat <<'EOF'
Usage: ./uninstall.sh [OPTIONS]

Options:
  --dry-run               Print actions without changing files
  --restore <backup_dir>  Restore previously backed-up configs from ~/.config/.backup-nothing-*
  -h, --help              Show this help message
EOF
}

log_info() { printf '[INFO] %s\n' "$*"; }
log_warn() { printf '[WARN] %s\n' "$*" >&2; }
log_plan() { printf '[DRY-RUN] %s\n' "$*"; }

run_cmd() {
  if [[ "$DRY_RUN" == "true" ]]; then
    log_plan "$*"
  else
    "$@"
  fi
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run)
      DRY_RUN=true
      ;;
    --restore)
      shift
      RESTORE_DIR="${1:-}"
      if [[ -z "$RESTORE_DIR" ]]; then
        printf 'Missing argument for --restore\n' >&2
        exit 2
      fi
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      printf 'Unknown option: %s\n' "$1" >&2
      usage >&2
      exit 2
      ;;
  esac
  shift
done

TARGETS=(
  "hypr"
  "quickshell/nothing"
  "kitty"
  "nothing/scripts/nothing-ctl.sh"
)

for rel in "${TARGETS[@]}"; do
  dest="$CONFIG_HOME/$rel"
  if [[ -L "$dest" ]]; then
    target_path="$(readlink -f "$dest" 2>/dev/null || readlink "$dest" || true)"
    if [[ "$target_path" == "$SCRIPT_DIR"* ]]; then
      run_cmd rm "$dest"
      log_info "Removed repo symlink: $dest"
    else
      log_warn "Skipping symlink not owned by this repo: $dest -> $target_path"
    fi
  elif [[ -e "$dest" ]]; then
    log_warn "Skipping non-symlink path (left untouched): $dest"
  else
    log_info "Not present: $dest"
  fi
done

if [[ -n "$RESTORE_DIR" ]]; then
  if [[ ! -d "$RESTORE_DIR" ]]; then
    log_warn "Backup directory not found: $RESTORE_DIR"
    exit 1
  fi
  for rel in "${TARGETS[@]}"; do
    src="$RESTORE_DIR/$rel"
    dest="$CONFIG_HOME/$rel"
    if [[ -e "$src" || -L "$src" ]]; then
      if [[ -e "$dest" || -L "$dest" ]]; then
        log_warn "Cannot restore $rel: destination already exists at $dest"
      else
        run_cmd mkdir -p "$(dirname "$dest")"
        run_cmd mv "$src" "$dest"
        log_info "Restored $src -> $dest"
      fi
    fi
  done
fi

if [[ "$DRY_RUN" == "true" ]]; then
  log_info "Dry-run complete. No files were modified."
else
  log_info "Uninstall complete."
fi
