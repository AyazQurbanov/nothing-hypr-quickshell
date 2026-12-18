---
name: github-dotfiles-publish
description: >-
  Use when initializing Git, staging, committing, creating a GitHub repository,
  or pushing the completed Hyprland + Quickshell dotfiles under the user's
  authenticated GitHub account via gh CLI.
---

# GitHub Dotfiles Publish Runbook

Authenticated GitHub CLI (`gh`) status on this machine:
- Account: **`AyazQurbanov`** (HTTPS, token scopes: `gist`, `read:org`, `repo`, `workflow`).
- Note: Global `git config user.name` and `user.email` may be unset — always verify before committing!

## Pre-Publish Checklist (Run Every Step)

1. **Validate Everything First:**
   ```powershell
   python .agents/skills/windows-dryrun-and-validate/scripts/validate_dotfiles.py --strict
   ```
   Fix all errors (and resolve or justify every warning).

2. **Check `gh` Auth & Git Identity (Never Print Tokens):**
   ```powershell
   gh auth status; git config user.name; git config user.email
   ```
   If `user.name` or `user.email` is empty, query GitHub metadata safely:
   ```powershell
   gh api user --jq '{login, id, name}'
   ```
   Ask the user to confirm repo-local identity (or use GitHub noreply email `<id>+<login>@users.noreply.github.com`) and set **locally**:
   ```powershell
   git config user.name "<name_or_login>"
   git config user.email "<confirmed_email>"
   ```

3. **Initialize Repo Safely (If `.git` Doesn't Exist Yet):**
   - Ensure `.gitattributes`, `.editorconfig`, and `.gitignore` are in place **before** staging so LF normalization takes effect immediately!
   ```powershell
   git init -b main
   ```

4. **Mark Executable Linux Scripts:**
   Windows NTFS does not store POSIX `+x` bits — set them in the Git index explicitly for every `.sh` (and executable Python CLI script):
   ```powershell
   git add .
   git ls-files '*.sh' | ForEach-Object { git update-index --chmod=+x $_ }
   ```
   Verify with `git ls-files --stage '*.sh'` (expect `100755`).

5. **Inspect Diff & Secret Safety:**
   ```powershell
   git status --short
   git diff --cached --stat
   ```
   Confirm **zero** proprietary fonts (`NDot` / `NType`), **zero** personal caches/tokens/keys/private wallpapers, and **zero** stray scratch files are staged.

6. **Commit with Conventional Message:**
   ```powershell
   git commit -m "feat: initial Nothing OS Hyprland (Lua) + Quickshell dotfiles"
   ```

7. **Confirm Repository Name & Visibility With the User Before Creating/Pushing:**
   - **Never** silently create a public repository without user confirmation of:
     - Repository name (suggestion: `nothing-hypr-quickshell` or `dotfiles-nothing-os`)
     - Visibility (`public` vs `private`)
     - Whether to push directly to `origin/main`
   - Once confirmed:
   ```powershell
   gh repo create <repo-name> --<public|private> --source=. --remote=origin --push
   ```
   *(If a remote already exists, inspect `git remote -v` and push normally with `git push -u origin main`. **Never** force-push.)*

8. **Post-Push Verification:**
   ```powershell
   gh repo view --web   # optional, or print URL with: gh repo view --json url --jq .url
   ```
   Include the exact repo URL, commit hash, and EndeavourOS clone command (`git clone ...`) in the final handoff message.
