#!/usr/bin/env bash
set -euo pipefail

# Nothing OS Hyprland + Quickshell hardware/session control helper.
# Invoked by Hyprland keybinds and Quickshell Control Center actions.

QS_CONFIG="nothing"

qs_ipc() {
  if command -v qs >/dev/null 2>&1; then
    qs -c "$QS_CONFIG" ipc call "$@" >/dev/null 2>&1 || true
  fi
}

notify_msg() {
  local summary="$1"
  local body="${2:-}"
  if command -v notify-send >/dev/null 2>&1; then
    notify-send -a "Nothing OS" "$summary" "$body" || true
  fi
}

read_sink_state() {
  if ! command -v wpctl >/dev/null 2>&1; then
    printf '0 false\n'
    return
  fi
  local raw pct muted
  raw="$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null || printf 'Volume: 0.00')"
  pct="$(awk '{printf "%d", ($2 * 100) + 0.5}' <<<"$raw")"
  if [[ "$raw" == *"[MUTED]"* ]]; then
    muted="true"
  else
    muted="false"
  fi
  printf '%s %s\n' "$pct" "$muted"
}

cmd_volume() {
  local op="$1"
  command -v wpctl >/dev/null 2>&1 || exit 0
  case "$op" in
    up)   wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+ ;;
    down) wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%- ;;
    mute) wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle ;;
    *)    exit 1 ;;
  esac
  local pct muted
  read -r pct muted <<<"$(read_sink_state)"
  qs_ipc osd showVolume "$pct" "$muted"
}

cmd_mic_mute() {
  command -v wpctl >/dev/null 2>&1 || exit 0
  wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle
  local raw muted="false"
  raw="$(wpctl get-volume @DEFAULT_AUDIO_SOURCE@ 2>/dev/null || true)"
  if [[ "$raw" == *"[MUTED]"* ]]; then
    muted="true"
  fi
  qs_ipc osd showMic "$muted"
}

cmd_brightness() {
  local op="$1"
  command -v brightnessctl >/dev/null 2>&1 || exit 0
  # Gracefully exit on desktop PCs with no backlight device
  if ! brightnessctl -l 2>/dev/null | grep -q "backlight"; then
    exit 0
  fi
  case "$op" in
    up)   brightnessctl -q set 5%+ ;;
    down) brightnessctl -q set 5%- ;;
    *)    exit 1 ;;
  esac
  local cur max pct
  cur="$(brightnessctl get 2>/dev/null || printf '0')"
  max="$(brightnessctl max 2>/dev/null || printf '100')"
  if [[ "$max" -gt 0 ]]; then
    pct=$(( (cur * 100 + max / 2) / max ))
  else
    pct=0
  fi
  qs_ipc osd showBrightness "$pct"
}

cmd_screenshot() {
  local mode="$1"
  local out_dir="${XDG_PICTURES_DIR:-$HOME/Pictures}/Screenshots"
  mkdir -p "$out_dir"
  local stamp
  stamp="$(date +%Y%m%d-%H%M%S)"
  local out_file="$out_dir/nothing-${stamp}.png"

  if ! command -v grim >/dev/null 2>&1; then
    notify_msg "Screenshot unavailable" "Install grim + slurp + satty."
    exit 1
  fi

  if [[ "$mode" == "region" ]]; then
    if ! command -v slurp >/dev/null 2>&1; then
      notify_msg "Screenshot unavailable" "Install slurp for region selection."
      exit 1
    fi
    local region
    region="$(slurp 2>/dev/null || true)"
    [[ -n "$region" ]] || exit 0
    grim -g "$region" "$out_file"
  else
    grim "$out_file"
  fi

  if command -v wl-copy >/dev/null 2>&1; then
    wl-copy < "$out_file" || true
  fi

  if command -v satty >/dev/null 2>&1 && [[ "$mode" == "region" ]]; then
    satty --filename "$out_file" --output-filename "$out_file" --copy-command wl-copy &
  else
    notify_msg "Screenshot saved" "$out_file"
  fi
}

cmd_cliphist() {
  if ! command -v cliphist >/dev/null 2>&1 || ! command -v wl-copy >/dev/null 2>&1; then
    notify_msg "Clipboard unavailable" "Install cliphist and wl-clipboard."
    exit 0
  fi
  # Open launcher in clipboard quick-mode or fall back to terminal fzf if present
  if command -v qs >/dev/null 2>&1; then
    qs_ipc launcher toggleClipboard
  fi
}

cmd_lock() {
  if command -v qs >/dev/null 2>&1; then
    if qs -c "$QS_CONFIG" ipc call lock lock >/dev/null 2>&1; then
      exit 0
    fi
  fi
  if command -v hyprlock >/dev/null 2>&1; then
    exec hyprlock
  fi
  notify_msg "Lockscreen unavailable" "Neither Quickshell lock nor hyprlock responded."
}

cmd_reload() {
  if command -v hyprctl >/dev/null 2>&1; then
    hyprctl reload >/dev/null 2>&1 || true
  fi
  if command -v pkill >/dev/null 2>&1; then
    pkill -x quickshell >/dev/null 2>&1 || true
  fi
  if command -v qs >/dev/null 2>&1; then
    nohup qs -c "$QS_CONFIG" >/dev/null 2>&1 &
  fi
  notify_msg "Nothing OS Reloaded" "Hyprland Lua + Quickshell restarted."
}

cmd_launch_browser() {
  local bin="${1:-helium-browser}"
  if command -v "$bin" >/dev/null 2>&1; then
    exec "$bin"
  fi
  notify_msg "Helium Browser not installed" "Install via: yay -S helium-browser-bin"
}

cmd_launch_ayugram() {
  local bin="${1:-AyuGram}"
  if command -v "$bin" >/dev/null 2>&1; then
    exec "$bin"
  elif command -v AyuGram >/dev/null 2>&1; then
    exec AyuGram
  elif command -v ayugram-desktop >/dev/null 2>&1; then
    exec ayugram-desktop
  fi
  notify_msg "AyuGram Desktop not installed" "Install via: yay -S ayugram-desktop-bin"
}

cmd_power() {
  local action="${1:-}"
  case "$action" in
    lock)     cmd_lock ;;
    suspend)  systemctl suspend ;;
    reboot)   systemctl reboot ;;
    shutdown) systemctl poweroff ;;
    logout)   hyprctl dispatch exit ;;
    *)
      printf 'Usage: %s power <lock|suspend|reboot|shutdown|logout>\n' "$0" >&2
      exit 2
      ;;
  esac
}

main() {
  local subcmd="${1:-}"
  shift || true
  case "$subcmd" in
    vol-up)            cmd_volume up ;;
    vol-down)          cmd_volume down ;;
    vol-mute)          cmd_volume mute ;;
    mic-mute)          cmd_mic_mute ;;
    bright-up)         cmd_brightness up ;;
    bright-down)       cmd_brightness down ;;
    screenshot-region) cmd_screenshot region ;;
    screenshot-full)   cmd_screenshot full ;;
    cliphist)          cmd_cliphist ;;
    lock)              cmd_lock ;;
    reload)            cmd_reload ;;
    launch-browser)    cmd_launch_browser "${1:-}" ;;
    launch-ayugram)    cmd_launch_ayugram "${1:-}" ;;
    power)             cmd_power "${1:-}" ;;
    *)
      printf 'Usage: %s <vol-up|vol-down|vol-mute|mic-mute|bright-up|bright-down|screenshot-region|screenshot-full|cliphist|lock|reload|launch-browser|launch-ayugram|power>\n' "$0" >&2
      exit 2
      ;;
  esac
}

main "$@"
