#!/usr/bin/env python3
"""Static dry-run validator for Hyprland (Lua) + Quickshell (QML) dotfiles.

Designed to run on Windows (Python 3.13, stdlib only) before migrating to
EndeavourOS Linux. Checks encoding, BOM, LF endings, JSON/TOML, Lua & QML
delimiter/keyword balance, legacy Hyprland traps, hardcoded paths, secrets,
and shell script hygiene.
"""

from __future__ import annotations

import argparse
import json
import re
import subprocess
import sys
import tomllib
from dataclasses import dataclass
from pathlib import Path

SKIP_DIRS = {
    ".git",
    "node_modules",
    "__pycache__",
    ".cache",
    ".vscode",
    "dist",
    "scratch",
}

LF_EXTENSIONS = {
    ".lua",
    ".conf",
    ".qml",
    ".qmldir",
    ".sh",
    ".bash",
    ".zsh",
    ".fish",
    ".py",
    ".service",
    ".timer",
    ".target",
    ".desktop",
    ".rasi",
    ".kdl",
    ".ini",
    ".json",
    ".toml",
    ".yaml",
    ".yml",
    ".css",
    ".html",
    ".js",
    ".mjs",
    ".svg",
    ".md",
}

LF_FILENAMES = {"Makefile", "qmldir", ".gitattributes", ".editorconfig", ".gitignore"}

# Strong credential/token prefixes (checked everywhere, including .agents/)
SECRET_PATTERNS = [
    ("GitHub classic token", re.compile(r"\bghp_[A-Za-z0-9]{20,}\b")),
    ("GitHub OAuth token", re.compile(r"\bgho_[A-Za-z0-9]{20,}\b")),
    ("GitHub fine-grained token", re.compile(r"\bgithub_pat_[A-Za-z0-9_]{20,}\b")),
    ("AWS access key", re.compile(r"\bAKIA[0-9A-Z]{16}\b")),
    (
        "Private key block",
        re.compile(r"-----BEGIN (?:RSA|OPENSSH|EC|DSA|PRIVATE) KEY-----"),
    ),
]

LEGACY_HYPR_PATTERNS = [
    ("windowrulev2 (deprecated in Hyprland 0.53+)", re.compile(r"\bwindowrulev2\b")),
    ("workspace_swipe (removed)", re.compile(r"\bworkspace_swipe(?:_fingers|_min_fingers)?\s*=")),
    ("first_launch_animation (removed)", re.compile(r"\bfirst_launch_animation\b")),
    ("shadow:ignore_window (removed)", re.compile(r"\bignore_window\s*=")),
]

LEGACY_HYPRLANG_IN_LUA = [
    ("Legacy exec-once in .lua", re.compile(r"^\s*exec-once\s*=", re.MULTILINE)),
    ("Legacy bind = in .lua", re.compile(r"^\s*bind[elmr]*\s*=", re.MULTILINE)),
    ("Legacy windowrule = in .lua", re.compile(r"^\s*windowrule(?:v2)?\s*=", re.MULTILINE)),
]

HARDCODED_HOME_RE = re.compile(r"/home/(?!<|user\b|username\b|your_user\b)[a-zA-Z0-9_.-]+/")
WIN_PATH_RE = re.compile(r"[A-Za-z]:\\Users\\")
HEX_COLOR_RE = re.compile(r"#[0-9A-Fa-f]{6}(?:[0-9A-Fa-f]{2})?\b")


@dataclass
class Issue:
    severity: str  # "ERROR" | "WARN"
    relpath: str
    rule: str
    message: str


def is_agents_path(rel: Path) -> bool:
    return bool(rel.parts) and rel.parts[0] in {".agents", ".agent", "_agents", "_agent"}


def is_theme_or_preview(rel: Path) -> bool:
    parts_lower = {p.lower() for p in rel.parts}
    name_lower = rel.name.lower()
    return (
        "theme" in parts_lower
        or "preview" in parts_lower
        or "tokens" in name_lower
        or name_lower.endswith(".css")
        or name_lower.endswith(".svg")
    )


def iter_files(root: Path) -> list[Path]:
    results: list[Path] = []
    for path in root.rglob("*"):
        if not path.is_file():
            continue
        if any(part in SKIP_DIRS for part in path.relative_to(root).parts):
            continue
        results.append(path)
    return sorted(results)


def strip_lua_strings_and_comments(src: str) -> str:
    """Replace Lua comments and string literals with spaces/newlines."""
    out: list[str] = []
    i = 0
    n = len(src)
    while i < n:
        ch = src[i]
        # Long comment --[[ ... ]] or --[=[ ... ]=]
        if src[i : i + 2] == "--":
            m = re.match(r"--\[(=*)\[", src[i:])
            if m:
                eq = m.group(1)
                close_pat = f"]{eq}]"
                end = src.find(close_pat, i + len(m.group(0)))
                seg = src[i:] if end == -1 else src[i : end + len(close_pat)]
                out.append("\n" * seg.count("\n"))
                i = n if end == -1 else end + len(close_pat)
                continue
            end = src.find("\n", i)
            i = n if end == -1 else end
            continue
        # Long string [[ ... ]]
        m = re.match(r"\[(=*)\[", src[i:])
        if m:
            eq = m.group(1)
            close_pat = f"]{eq}]"
            end = src.find(close_pat, i + len(m.group(0)))
            seg = src[i:] if end == -1 else src[i : end + len(close_pat)]
            out.append("\n" * seg.count("\n"))
            i = n if end == -1 else end + len(close_pat)
            continue
        # Quoted strings
        if ch in {"'", '"'}:
            quote = ch
            i += 1
            while i < n:
                if src[i] == "\\":
                    i += 2
                    continue
                if src[i] == "\n":
                    out.append("\n")
                if src[i] == quote:
                    i += 1
                    break
                i += 1
            out.append('""')
            continue
        out.append(ch)
        i += 1
    return "".join(out)


def strip_qml_strings_and_comments(src: str) -> str:
    """Replace QML/JS comments and string/template literals with neutral chars."""
    out: list[str] = []
    i = 0
    n = len(src)
    while i < n:
        ch = src[i]
        if src[i : i + 2] == "//":
            end = src.find("\n", i)
            i = n if end == -1 else end
            continue
        if src[i : i + 2] == "/*":
            end = src.find("*/", i + 2)
            seg = src[i:] if end == -1 else src[i : end + 2]
            out.append("\n" * seg.count("\n"))
            i = n if end == -1 else end + 2
            continue
        if ch in {"'", '"', "`"}:
            quote = ch
            i += 1
            while i < n:
                if src[i] == "\\":
                    i += 2
                    continue
                if src[i] == "\n":
                    out.append("\n")
                if src[i] == quote:
                    i += 1
                    break
                i += 1
            out.append('""')
            continue
        out.append(ch)
        i += 1
    return "".join(out)


def check_balanced(text: str, pairs: dict[str, str]) -> str | None:
    closing = {v: k for k, v in pairs.items()}
    stack: list[str] = []
    for ch in text:
        if ch in pairs:
            stack.append(ch)
        elif ch in closing:
            if not stack or stack[-1] != closing[ch]:
                return f"Unmatched closing '{ch}'"
            stack.pop()
    if stack:
        return f"Unclosed '{stack[-1]}'"
    return None


def check_lua_keywords(cleaned: str) -> str | None:
    """Lightweight Lua block balance check (handles repeat/until & elseif)."""
    tokens = re.findall(r"\b(?:function|if|then|do|repeat|end|until|for|while)\b", cleaned)
    stack: list[str] = []
    pending_loop = False
    for tok in tokens:
        if tok in {"for", "while"}:
            pending_loop = True
            stack.append(tok)
        elif tok == "do":
            if pending_loop:
                pending_loop = False
            else:
                stack.append("do")
        elif tok in {"function", "if", "repeat"}:
            stack.append(tok)
        elif tok == "until":
            if not stack or stack[-1] != "repeat":
                return "Unexpected 'until' without matching 'repeat'"
            stack.pop()
        elif tok == "end":
            if not stack or stack[-1] == "repeat":
                return "Unexpected 'end'"
            stack.pop()
    if stack:
        return f"Unclosed Lua block(s): {', '.join(stack)}"
    return None


def check_git_shell_modes(root: Path, issues: list[Issue]) -> None:
    if not (root / ".git").exists():
        return
    try:
        proc = subprocess.run(
            ["git", "ls-files", "--stage"],
            cwd=root,
            capture_output=True,
            text=True,
            check=False,
        )
    except OSError:
        return
    if proc.returncode != 0:
        return
    for line in proc.stdout.splitlines():
        parts = line.split("\t", 1)
        if len(parts) != 2:
            continue
        meta, rel = parts
        mode = meta.split()[0]
        if rel.endswith(".sh") and mode != "100755":
            issues.append(
                Issue(
                    "WARN",
                    rel,
                    "git-chmod",
                    f"Tracked shell script has mode {mode}; run: git update-index --chmod=+x {rel}",
                )
            )


def validate_file(root: Path, path: Path, issues: list[Issue]) -> None:
    rel = path.relative_to(root)
    rel_s = rel.as_posix()
    suffix = path.suffix.lower()
    in_agents = is_agents_path(rel)

    needs_text_check = suffix in LF_EXTENSIONS or path.name in LF_FILENAMES
    raw = path.read_bytes()

    if not needs_text_check and raw.startswith(b"#!"):
        needs_text_check = True
    if not needs_text_check:
        return

    # 1. BOM check
    if raw.startswith(b"\xef\xbb\xbf"):
        issues.append(Issue("ERROR", rel_s, "utf8-bom", "File has UTF-8 BOM; save without BOM"))
        raw = raw[3:]

    # 2. UTF-8 decode check
    try:
        text = raw.decode("utf-8")
    except UnicodeDecodeError as exc:
        issues.append(Issue("ERROR", rel_s, "utf8-decode", f"Invalid UTF-8: {exc}"))
        return

    # 3. LF line-ending check
    if b"\r\n" in raw:
        issues.append(
            Issue("ERROR", rel_s, "line-endings", "Contains CRLF (\\r\\n); convert to LF (\\n)")
        )

    # 4. Secret scan (always active, including .agents/)
    for label, pat in SECRET_PATTERNS:
        if pat.search(text):
            issues.append(Issue("ERROR", rel_s, "secret", f"Possible leaked secret: {label}"))

    # 5. Structured syntax validation (JSON / TOML)
    if suffix == ".json":
        try:
            json.loads(text)
        except json.JSONDecodeError as exc:
            issues.append(Issue("ERROR", rel_s, "json-syntax", str(exc)))
    elif suffix == ".toml":
        try:
            tomllib.loads(text)
        except tomllib.TOMLDecodeError as exc:
            issues.append(Issue("ERROR", rel_s, "toml-syntax", str(exc)))

    # Skip doc/skill-specific heuristic checks inside .agents/
    if in_agents or rel_s in {"PROMPT.md", "AGENTS.md"}:
        return

    # 6. Portability checks for Linux runtime files
    if suffix in {".lua", ".conf", ".qml", ".sh", ".bash", ".zsh", ".fish", ".service", ".desktop"}:
        if HARDCODED_HOME_RE.search(text):
            issues.append(
                Issue("WARN", rel_s, "hardcoded-home", "Hardcoded /home/<user>/ path found")
            )
        if WIN_PATH_RE.search(text):
            issues.append(
                Issue("ERROR", rel_s, "windows-path", "Windows C:\\Users\\ path inside Linux config")
            )

    # 7. Legacy Hyprland traps
    if suffix in {".conf", ".lua"}:
        for label, pat in LEGACY_HYPR_PATTERNS:
            if pat.search(text):
                issues.append(Issue("ERROR", rel_s, "hypr-legacy", label))

    # 8. Lua checks
    if suffix == ".lua":
        cleaned = strip_lua_strings_and_comments(text)
        err = check_balanced(cleaned, {"(": ")", "{": "}", "[": "]"})
        if err:
            issues.append(Issue("ERROR", rel_s, "lua-delimiters", err))
        kw_err = check_lua_keywords(cleaned)
        if kw_err:
            issues.append(Issue("ERROR", rel_s, "lua-blocks", kw_err))
        for label, pat in LEGACY_HYPRLANG_IN_LUA:
            if pat.search(cleaned):
                issues.append(Issue("ERROR", rel_s, "lua-hyprlang", label))

    # 9. QML checks
    if suffix == ".qml":
        cleaned = strip_qml_strings_and_comments(text)
        err = check_balanced(cleaned, {"(": ")", "{": "}", "[": "]"})
        if err:
            issues.append(Issue("ERROR", rel_s, "qml-delimiters", err))
        if re.search(r"^\s*import\s+QtGraphicalEffects\b", cleaned, re.MULTILINE):
            issues.append(
                Issue(
                    "ERROR",
                    rel_s,
                    "qml-qt5",
                    "Deprecated Qt5 QtGraphicalEffects import; use QtQuick.Effects",
                )
            )
        if not re.search(r"^\s*import\s+", cleaned, re.MULTILINE):
            issues.append(Issue("WARN", rel_s, "qml-import", "No import statement detected"))
        if not is_theme_or_preview(rel):
            hits = sorted(set(HEX_COLOR_RE.findall(text)))
            if hits:
                sample = ", ".join(hits[:4])
                issues.append(
                    Issue(
                        "WARN",
                        rel_s,
                        "qml-raw-hex",
                        f"Raw hex color(s) outside Theme/tokens ({sample}); prefer Theme tokens",
                    )
                )

    # 10. Shell script checks
    if suffix == ".sh":
        first_line = text.splitlines()[0] if text else ""
        if not first_line.startswith("#!"):
            issues.append(Issue("ERROR", rel_s, "sh-shebang", "Missing #! shebang line"))
        elif "bash" in first_line and "set -euo pipefail" not in text:
            issues.append(
                Issue("WARN", rel_s, "sh-strict", "Bash script missing 'set -euo pipefail'")
            )


def main() -> int:
    parser = argparse.ArgumentParser(description="Validate Hyprland + Quickshell dotfiles.")
    parser.add_argument("--root", type=Path, default=Path.cwd(), help="Workspace root directory")
    parser.add_argument("--strict", action="store_true", help="Treat warnings as errors")
    args = parser.parse_args()

    root = args.root.resolve()
    if not root.exists():
        print(f"ERROR: root path does not exist: {root}", file=sys.stderr)
        return 2

    files = iter_files(root)
    issues: list[Issue] = []
    for path in files:
        validate_file(root, path, issues)
    check_git_shell_modes(root, issues)

    errors = [i for i in issues if i.severity == "ERROR"]
    warnings = [i for i in issues if i.severity == "WARN"]

    for item in issues:
        print(f"[{item.severity}] {item.relpath} ({item.rule}): {item.message}")

    print(
        f"\nScanned {len(files)} file(s) under {root.name}: "
        f"{len(errors)} error(s), {len(warnings)} warning(s)."
    )
    if errors or (args.strict and warnings):
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
