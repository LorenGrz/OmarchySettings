# 0002. Public repo, personal settings in optional local files

## Status

Proposed

## Date

2026-11-26

## Context

This repo is going public as a shareable Omarchy setup. Some tracked configs carried data that identifies the
author or one machine: git identity, a sudoers rule with a hard-coded username, an employer web app binding, a
database connection, the monitor layout of one laptop. Those settings are still needed on the author's machines,
and `install.sh` links every file under `dotfiles/` as a symlink, so whatever lives in a tracked file is public.

## Decision

Tracked configs stay generic and load an optional, untracked local file when it exists:

- `hypr/hyprland.lua` requires `hypr.local` last, only if `~/.config/hypr/local.lua` exists (checked with
  `io.open`, the same idiom `looknfeel.lua` uses), so errors inside it still surface in `hyprctl configerrors`.
- `git/config` ends with `[include] path = ~/.config/git/config.local`; git ignores a missing include.
- Shell snippets use `$(id -un)` / `$HOME` instead of a username or home path.

The local files are not created or linked by `install.sh`. The author keeps them in a separate private repo
(`omarchy-loren`), which restores them on a new machine.

## Alternatives considered

- **Delete the personal settings** — simpler, but the author loses them on every new machine.
- **Two public/private copies of each file** — every change has to be made twice and they drift.
- **`pcall(require, "hypr.local")`** — shorter, but it would also swallow syntax errors in the local file.

## Consequences

The public tree works without any local file. Two leak paths remain because the tracked files are symlinks:
`git config --global` writes into the tracked `git/config` when `~/.gitconfig` does not exist, and VS Code
extensions write connections into the tracked `settings.json`. Both are documented in README "Personal
overrides"; check `git diff` before committing.
