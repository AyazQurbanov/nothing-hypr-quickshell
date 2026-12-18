#!/usr/bin/env python3
"""Synchronize Nothing OS design tokens from theme/tokens.json to all targets.

Generates (UTF-8 without BOM, LF line endings):
  - hypr/colors.lua
  - hypr/hyprlock.conf
  - quickshell/nothing/theme/tokens.json
  - quickshell/nothing/theme/TokensDefaults.js
  - kitty/nothing.conf
  - preview/tokens.css
  - preview/tokens.js

Use --check to verify all generated outputs match theme/tokens.json cleanly.
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path
from typing import Any

GENERATED_NOTE = "Auto-generated from theme/tokens.json by scripts/sync_tokens.py — do not edit manually."


def camel_to_kebab(name: str) -> str:
    return re.sub(r"([a-z0-9])([A-Z])", r"\1-\2", name).lower()


def hex_to_hypr_rgba(hex_color: str, alpha: str = "ff") -> str:
    cleaned = hex_color.lstrip("#").lower()
    if len(cleaned) == 8:
        return f"rgba({cleaned})"
    if len(cleaned) == 6:
        return f"rgba({cleaned}{alpha.lower()})"
    raise ValueError(f"Unsupported hex color: {hex_color}")


def hex_to_rgb_tuple(hex_color: str) -> tuple[int, int, int]:
    cleaned = hex_color.lstrip("#")
    if len(cleaned) not in {6, 8}:
        raise ValueError(f"Unsupported hex color: {hex_color}")
    return int(cleaned[0:2], 16), int(cleaned[2:4], 16), int(cleaned[4:6], 16)


def hex_to_css_rgba(hex_color: str, alpha_override: float | None = None) -> str:
    cleaned = hex_color.lstrip("#")
    r, g, b = hex_to_rgb_tuple(hex_color)
    if alpha_override is not None:
        return f"rgba({r}, {g}, {b}, {alpha_override:.2f})"
    if len(cleaned) == 8:
        a = int(cleaned[6:8], 16) / 255.0
        return f"rgba({r}, {g}, {b}, {a:.2f})"
    return f"rgb({r}, {g}, {b})"


def lua_escape(value: str) -> str:
    return value.replace("\\", "\\\\").replace('"', '\\"')


def lua_table_str(data: dict[str, Any], indent: int = 2) -> str:
    pad = " " * indent
    inner = " " * (indent + 2)
    lines = ["{"]
    for key, val in data.items():
        if isinstance(val, str):
            lines.append(f'{inner}{key} = "{lua_escape(val)}",')
        elif isinstance(val, bool):
            lines.append(f'{inner}{key} = {"true" if val else "false"},')
        elif isinstance(val, (int, float)):
            lines.append(f"{inner}{key} = {val},")
        elif isinstance(val, list):
            items = ", ".join(str(v) for v in val)
            lines.append(f"{inner}{key} = {{ {items} }},")
        elif isinstance(val, dict):
            nested = lua_table_str(val, indent + 2)
            lines.append(f"{inner}{key} = {nested},")
    lines.append(f"{pad}}}")
    return "\n".join(lines)


def render_hypr_colors(tokens: dict[str, Any]) -> str:
    dark = tokens["color"]["dark"]
    light = tokens["color"]["light"]
    shell = tokens["shell"]
    motion = tokens["motion"]
    radii = tokens["radii"]

    lines = [
        f"-- {GENERATED_NOTE}",
        "-- Hyprland 0.55+/0.56+ Lua palette, layout metrics, and motion curves.",
        "",
        "local M = {}",
        "",
        f"M.dark = {lua_table_str(dark, 0)}",
        "",
        f"M.light = {lua_table_str(light, 0)}",
        "",
        "-- Default active theme palette (switchable to M.light if desired)",
        "M.active = M.dark",
        "",
        f"M.shell = {lua_table_str(shell, 0)}",
        "",
        f"M.radii = {lua_table_str(radii, 0)}",
        "",
        f"M.motion = {lua_table_str(motion, 0)}",
        "",
        "function M.rgba(hex_color, alpha_hex)",
        '  local clean = tostring(hex_color or "#000000"):gsub("^#", "")',
        "  if #clean == 8 then",
        '    return "rgba(" .. clean .. ")"',
        "  end",
        '  return "rgba(" .. clean .. (alpha_hex or "ff") .. ")"',
        "end",
        "",
        "return M",
        "",
    ]
    return "\n".join(lines)


def render_hyprlock_conf(tokens: dict[str, Any]) -> str:
    dark = tokens["color"]["dark"]
    typo = tokens["typography"]
    dot_font = typo["displayDot"]["family"]
    sans_font = typo["sans"]["family"]
    mono_font = typo["mono"]["family"]

    bg_void = hex_to_hypr_rgba(dark["bgVoid"], "ff")
    bg_surface = hex_to_hypr_rgba(dark["bgSurface"], "ff")
    border_hairline = hex_to_hypr_rgba(dark["borderHairline"], "ff")
    border_active = hex_to_hypr_rgba(dark["borderActive"], "ff")
    text_primary = hex_to_hypr_rgba(dark["textPrimary"], "ff")
    text_secondary = hex_to_hypr_rgba(dark["textSecondary"], "ff")
    text_muted = hex_to_hypr_rgba(dark["textMuted"], "ff")
    accent_red = hex_to_hypr_rgba(dark["accentRed"], "ff")

    return "\n".join(
        [
            f"# {GENERATED_NOTE}",
            "# Optional native hyprlock fallback styled in Nothing OS 3/4 OLED monochrome.",
            "# Primary lockscreen is Quickshell WlSessionLock (qs ipc call lock lock).",
            "",
            "general {",
            "  hide_cursor = true",
            "  grace = 0",
            "}",
            "",
            "background {",
            "  monitor =",
            f"  color = {bg_void}",
            "}",
            "",
            "label {",
            "  monitor =",
            '  text = cmd[update:1000] date +"%H"',
            f"  color = {text_primary}",
            "  font_size = 116",
            f"  font_family = {dot_font}",
            "  position = 0, 150",
            "  halign = center",
            "  valign = center",
            "}",
            "",
            "label {",
            "  monitor =",
            '  text = cmd[update:1000] date +"%M"',
            f"  color = {text_primary}",
            "  font_size = 116",
            f"  font_family = {dot_font}",
            "  position = 0, 32",
            "  halign = center",
            "  valign = center",
            "}",
            "",
            "label {",
            "  monitor =",
            '  text = cmd[update:60000] date +"%A · %d %b"',
            f"  color = {text_secondary}",
            "  font_size = 14",
            f"  font_family = {sans_font}",
            "  position = 0, -68",
            "  halign = center",
            "  valign = center",
            "}",
            "",
            "input-field {",
            "  monitor =",
            "  size = 240, 44",
            "  outline_thickness = 1",
            "  dots_size = 0.24",
            "  dots_spacing = 0.35",
            "  dots_center = true",
            f"  outer_color = {border_hairline}",
            f"  inner_color = {bg_surface}",
            f"  font_color = {text_primary}",
            f"  check_color = {border_active}",
            f"  fail_color = {accent_red}",
            "  fade_on_empty = false",
            f'  placeholder_text = <span foreground="{dark["textMuted"]}">PASSCODE</span>',
            "  fail_text = AUTH FAILED",
            "  rounding = 22",
            f"  font_family = {mono_font}",
            "  position = 0, -140",
            "  halign = center",
            "  valign = center",
            "}",
            "",
            "label {",
            "  monitor =",
            "  text = ( NOTHING OS · FALLBACK LOCK )",
            f"  color = {text_muted}",
            "  font_size = 10",
            f"  font_family = {mono_font}",
            "  position = 0, 28",
            "  halign = center",
            "  valign = bottom",
            "}",
            "",
        ]
    )


def render_quickshell_tokens_json(tokens: dict[str, Any]) -> str:
    return json.dumps(tokens, indent=2, ensure_ascii=False) + "\n"


def render_quickshell_defaults_js(tokens: dict[str, Any]) -> str:
    payload = json.dumps(tokens, indent=2, ensure_ascii=False)
    return "\n".join(
        [
            f"// {GENERATED_NOTE}",
            "// Synchronous frame-0 token defaults for Theme.qml before FileView finishes loading.",
            ".pragma library",
            "",
            f"var TOKENS = {payload};",
            "",
        ]
    )


def render_kitty_nothing(tokens: dict[str, Any]) -> str:
    term = tokens["terminal"]["dark"]
    ansi = term["ansi"]
    lines = [
        f"# {GENERATED_NOTE}",
        "# Nothing OS 3/4 OLED monochrome palette for Kitty terminal.",
        "",
        f"foreground {term['foreground']}",
        f"background {term['background']}",
        f"cursor {term['cursor']}",
        f"cursor_text_color {term['cursorText']}",
        f"selection_foreground {term['selectionForeground']}",
        f"selection_background {term['selectionBackground']}",
        f"url_color {term['urlColor']}",
        "",
        f"active_border_color {term['activeBorderColor']}",
        f"inactive_border_color {term['inactiveBorderColor']}",
        f"bell_border_color {term['bellBorderColor']}",
        "",
        f"tab_bar_background {term['tabBarBackground']}",
        f"active_tab_foreground {term['activeTabForeground']}",
        f"active_tab_background {term['activeTabBackground']}",
        f"inactive_tab_foreground {term['inactiveTabForeground']}",
        f"inactive_tab_background {term['inactiveTabBackground']}",
        "",
        "# Standard & bright ANSI palette (disciplined contrast, Nothing Red on color1)",
    ]
    for idx in range(16):
        key = f"color{idx}"
        lines.append(f"{key} {ansi[key]}")
    lines.append("")
    return "\n".join(lines)


def render_preview_css(tokens: dict[str, Any]) -> str:
    dark = tokens["color"]["dark"]
    light = tokens["color"]["light"]
    typo = tokens["typography"]
    radii = tokens["radii"]
    spacing = tokens["spacing"]
    shell = tokens["shell"]
    motion = tokens["motion"]
    rules = tokens["rules"]

    def font_stack(entry: dict[str, Any]) -> str:
        parts = [f"'{entry['family']}'"]
        for fb in entry.get("fallback", []):
            if fb in {"monospace", "sans-serif", "serif"}:
                parts.append(fb)
            else:
                parts.append(f"'{fb}'")
        return ", ".join(parts)

    def bezier_css(pts: list[float]) -> str:
        return f"cubic-bezier({pts[0]}, {pts[1]}, {pts[2]}, {pts[3]})"

    lines = [
        f"/* {GENERATED_NOTE} */",
        "",
        ":root,",
        '[data-theme="dark"] {',
    ]
    for key, val in dark.items():
        css_val = hex_to_css_rgba(val) if len(val.lstrip("#")) == 8 else val
        lines.append(f"  --color-{camel_to_kebab(key)}: {css_val};")
    lines.append("")
    lines.append(f"  --font-display-dot: {font_stack(typo['displayDot'])};")
    lines.append(f"  --font-sans: {font_stack(typo['sans'])};")
    lines.append(f"  --font-mono: {font_stack(typo['mono'])};")
    lines.append("")
    for key, val in typo["sizes"].items():
        lines.append(f"  --size-{camel_to_kebab(key)}: {val}px;")
    for key, val in typo["tracking"].items():
        lines.append(f"  --tracking-{camel_to_kebab(key)}: {val}px;")
    lines.append("")
    for key, val in radii.items():
        lines.append(f"  --radius-{camel_to_kebab(key)}: {val}px;")
    lines.append("")
    for key, val in spacing.items():
        lines.append(f"  --space-{camel_to_kebab(key)}: {val}px;")
    lines.append("")
    for key, val in shell.items():
        lines.append(f"  --shell-{camel_to_kebab(key)}: {val}px;")
    lines.append("")
    lines.append(f"  --dur-instant: {motion['durationInstant']}ms;")
    lines.append(f"  --dur-fast: {motion['durationFast']}ms;")
    lines.append(f"  --dur-normal: {motion['durationNormal']}ms;")
    lines.append(f"  --dur-slow: {motion['durationSlow']}ms;")
    lines.append(f"  --ease-mechanical: {bezier_css(motion['bezierMechanical'])};")
    lines.append(f"  --ease-snappy: {bezier_css(motion['bezierSnappy'])};")
    lines.append(f"  --ease-exit: {bezier_css(motion['bezierExit'])};")
    lines.append(f"  --dot-matrix-opacity: {rules['dotMatrixOpacity']};")
    lines.append("}")
    lines.append("")
    lines.append('[data-theme="light"] {')
    for key, val in light.items():
        css_val = hex_to_css_rgba(val) if len(val.lstrip("#")) == 8 else val
        lines.append(f"  --color-{camel_to_kebab(key)}: {css_val};")
    lines.append("}")
    lines.append("")
    return "\n".join(lines)


def render_preview_js(tokens: dict[str, Any]) -> str:
    payload = json.dumps(tokens, indent=2, ensure_ascii=False)
    return "\n".join(
        [
            f"// {GENERATED_NOTE}",
            "// Offline token payload for preview/index.html (works over file:// without CORS).",
            f"window.NOTHING_TOKENS = {payload};",
            "",
        ]
    )


def build_outputs(root: Path, tokens: dict[str, Any]) -> dict[Path, str]:
    return {
        root / "hypr" / "colors.lua": render_hypr_colors(tokens),
        root / "hypr" / "hyprlock.conf": render_hyprlock_conf(tokens),
        root / "quickshell" / "nothing" / "theme" / "tokens.json": render_quickshell_tokens_json(tokens),
        root / "quickshell" / "nothing" / "theme" / "TokensDefaults.js": render_quickshell_defaults_js(tokens),
        root / "kitty" / "nothing.conf": render_kitty_nothing(tokens),
        root / "preview" / "tokens.css": render_preview_css(tokens),
        root / "preview" / "tokens.js": render_preview_js(tokens),
    }


def main() -> int:
    parser = argparse.ArgumentParser(description="Generate or verify Nothing OS token outputs.")
    parser.add_argument(
        "--root",
        type=Path,
        default=Path(__file__).resolve().parent.parent,
        help="Repository root directory",
    )
    parser.add_argument(
        "--tokens",
        type=Path,
        default=None,
        help="Path to canonical theme/tokens.json",
    )
    parser.add_argument(
        "--check",
        action="store_true",
        help="Verify generated files match theme/tokens.json without modifying files",
    )
    args = parser.parse_args()

    root = args.root.resolve()
    tokens_path = (args.tokens or (root / "theme" / "tokens.json")).resolve()
    if not tokens_path.is_file():
        print(f"ERROR: tokens file not found: {tokens_path}", file=sys.stderr)
        return 2

    try:
        tokens = json.loads(tokens_path.read_text(encoding="utf-8"))
    except json.JSONDecodeError as exc:
        print(f"ERROR: invalid JSON in {tokens_path}: {exc}", file=sys.stderr)
        return 2

    outputs = build_outputs(root, tokens)
    out_of_sync: list[str] = []

    for target, expected in outputs.items():
        rel = target.relative_to(root).as_posix()
        expected_bytes = expected.encode("utf-8")
        if args.check:
            if not target.is_file():
                print(f"[MISSING] {rel}")
                out_of_sync.append(rel)
                continue
            actual_bytes = target.read_bytes()
            if actual_bytes != expected_bytes:
                print(f"[STALE]   {rel}")
                out_of_sync.append(rel)
            else:
                print(f"[OK]      {rel}")
        else:
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_bytes(expected_bytes)
            print(f"[SYNCED]  {rel}")

    if args.check:
        if out_of_sync:
            print(
                f"\nToken check FAILED: {len(out_of_sync)} file(s) out of sync. "
                "Run: python scripts/sync_tokens.py",
                file=sys.stderr,
            )
            return 1
        print(f"\nToken check PASSED: all {len(outputs)} generated file(s) match theme/tokens.json.")
        return 0

    print(f"\nSynced {len(outputs)} generated file(s) from theme/tokens.json.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
