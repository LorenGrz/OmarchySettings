# OmarchySettings - Repository Context

## Purpose

A shareable Omarchy setup: the user override layer (Hyprland, shell, terminal, editors, scripts and package lists) that turns a fresh Omarchy install into this desktop. Nothing personal lives here: identity and machine-specific settings go in optional local files (see README, "Personal overrides"), kept by the author in a separate private repo, `omarchy-loren`.

## Stack

_Not detected automatically - fill in._

## Commands

See AGENTS.md for detected commands.

## Repo facts

- Owner: LorenGrz
- Base branch: `main`. Single branch flow on `main`. See "Workflow contract" in AGENTS.md for the full picture and what's actually enforced.

- Terminal: zsh prompt pinned to the bottom (`dotfiles/.config/zsh/bottom-prompt.zsh`) and pokefetch redrawn on resize until the first command; both tested in real Ghostty with Hyprland tiling (2026-11-08); also on in foot.

- Default terminal: Ghostty (only entry in `xdg-terminals.list`), foot still installed and configured (2026-12-24); default browser Chrome, which also opens PDFs; `OMARCHY_SETTINGS_DEFAULT_BROWSER=0` skips it (2026-11-30).

- Android without Android Studio: SDK in `~/Android/Sdk` (not managed by this repo; `ANDROID_HOME` set in `.zshrc`/`.bashrc` if it exists), `emulator -avd <name>` for the emulator, `scrcpy` for a real phone, `jdk21-openjdk` to build; VS Code user tasks open the emulator and run Expo apps (2026-12-24).

Last validated: 2026-12-24
