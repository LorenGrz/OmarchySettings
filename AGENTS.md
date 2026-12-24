# AGENTS.md

Single source of truth for humans and AI agents (Codex, Cursor, Claude, others) working on **OmarchySettings**. If this file and the code disagree, the code wins - fix this file.

## Documentation map (read this instead of the code)

1. `AGENTS.md` (this file) - map, how we work, workflow contract.
2. `.agents/CONTEXT.md` - current stack/architecture snapshot and repo facts.
3. `docs/plans/HANDOFF.md` - current state and how to resume, read first if work is mid-flight.
4. `docs/decisions/` - ADRs: why a non-trivial trade-off was decided the way it was.

## Purpose

A shareable Omarchy setup: the user override layer (Hyprland, shell, terminal, editors, scripts and package lists) that turns a fresh Omarchy install into this desktop. Nothing personal lives here: identity and machine-specific settings go in optional local files (see README, "Personal overrides"), kept by the author in a separate private repo, `omarchy-loren`.

## Stack

_Not detected automatically - fill in._

## Commands

- `./packages.sh`: first step on a new machine. Installs `packages/{pacman,aur}.txt`, the ArtCraft apps in `packages/artcraft.txt` (from the third-party `[artcraft]` pacman repo when it is configured, otherwise as `<app>-bin` from the Omarchy repo or the AUR, [ADR 0005](docs/decisions/0005-artcraft-repo-first.md)), the web apps in `packages/webapps.txt` (Slack as a web app, never the native client), the VS Code extensions in `packages/vscode-extensions.txt`, removes what Omarchy ships and this setup replaces (`packages/remove.txt`, kept by hand; `webapp:<name>` lines remove a web app, [ADR 0003](docs/decisions/0003-remove-list.md)) and enables the user services. `./packages.sh --export` refreshes the lists from this machine. `--group defaults|terminal|apps` installs one slice (`packages/defaults.txt`, `packages/terminal.txt`; apps = rest of pacman+aur, ArtCraft, web apps, VS Code extensions, removals); `--list <group>` prints what it would install without sudo.
- `./install.sh`: links `dotfiles/` into `$HOME` (backs up what it replaces), copies `system/` with sudo, applies the theme, sets the default browser from `preferences/default-browser` (`omarchy default browser <name>`, PDFs open in it too; `OMARCHY_SETTINGS_DEFAULT_BROWSER=0` skips it, as the `post-update.d` hook does so an update keeps a browser picked from the menu, [ADR 0004](docs/decisions/0004-default-browser-opens-pdfs.md)) and reloads the desktop. The default terminal is the first entry of `dotfiles/.config/xdg-terminals.list` (Ghostty; foot stays installed and configured, but is not listed). `--group defaults|terminal|apps` does only that group's dotfiles and steps (dotfile-to-group map is `dotfile_group` in `install.sh`); without the flag everything runs as before (the `post-update.d` hook relies on that).
- `pokefetch` (`dotfiles/.local/bin`): runs on every new terminal from `.zshrc`/`.bashrc`. Random Pokémon on the left (large/small/none depending on terminal size, art from `pokemon-colorscripts` cloned by `packages.sh` into `~/.local/share/pokemon-colorscripts`) and fastfetch on the right (`dotfiles/.config/fastfetch/config.jsonc`). `pokefetch <name>` shows a specific one; `pokefetch --replay` redraws this shell's last pick for the current size. Every line is cut with `…` at the terminal width so the art never wraps; if the art does not fit next to 24 columns of info, only the info is shown.
- `bottom-prompt.zsh` (`dotfiles/.config/zsh`, sourced from `.zshrc`, Ghostty and foot, detected by `TERM_PROGRAM` or the shell's parent process; not in tmux): prompt pinned to the bottom with a dim separator line, output filling from the top. On resize it wipes everything after the last output (saved cursor) and redraws; until the first command it repaints the header with `BOTTOM_PROMPT_HEADER_CMD` (`pokefetch --replay`). `bottom-prompt off|on` per session; tunables `BOTTOM_PROMPT_RULE`, `BOTTOM_PROMPT_RULE_PCT`, `BOTTOM_PROMPT_RULE_CHAR`, `BOTTOM_PROMPT_LINES`, `BOTTOM_PROMPT_SKIP`.
- `ai-usage claude|codex` (`dotfiles/.local/bin`): AI usage for fastfetch, computed with jq from `~/.claude/projects` and `~/.codex/sessions`, cached 5 min in `~/.cache/pokefetch`. Shows USD cost too when `ccusage` is installed.
- `suspend-later [--force|--cancel]` (`dotfiles/.local/bin`): suspends the PC in 30 s through a systemd user timer (`suspend-later.timer`), so an agent driven remotely (T3 Code) can answer before the connection drops. Aborts and lists active work (running Docker containers; install/build/test processes such as pnpm/npm install|build|test, tsc, vitest, Maven, Gradle) unless `--force`. Polkit allows it without a password while the graphical session is active. When the timer fires (`--fire`), it ignores T3 Code's `block` sleep inhibitor (held while an agent works, including the one that asked to suspend) and refuses, with a notification, if any other app holds a `block` sleep inhibitor. Ignoring inhibitors needs polkit auth, so it runs `sudo -n /usr/bin/systemctl suspend --check-inhibitors=no`, allowed without a password by `/etc/sudoers.d/suspend-later` (installed by hand, not managed by this repo): `<user> ALL=(root) NOPASSWD: /usr/bin/systemctl suspend --check-inhibitors=no`.
- Validate Hyprland changes with `hyprctl reload` and an empty `hyprctl configerrors`.

## Workflow contract

These rules describe what is enforced today. If a row says "nothing (convention only)", that rule is not mechanically enforced.

| Rule | Documented | Enforced by |
|---|---|---|
| Single branch flow - `main` is both base and release branch | this section | nothing (convention only) |
| Work branches named `feat/`, `fix/`, `chore/`, `refactor/` | this section | nothing (convention only) |
| Conventional Commit subjects | this section | nothing (convention only) |
| Public repo: no personal data (names, emails, usernames, `/home/<user>` paths, hostnames, IPs, employer URLs, machine monitor layouts, private repo names, secrets). Machine/identity settings go in the optional local files listed in README "Personal overrides" ([ADR 0002](docs/decisions/0002-public-repo-local-overrides.md)) | this section | nothing (convention only) |
| No CI configured | this section | nothing (convention only) |
| Repo allows: squash=true, merge-commit=true, rebase=true; delete-branch-on-merge=false | this section | GitHub repo settings (`gh repo view`) |

Changing any rule above: update this table and every enforcement point in the same change, and record it in `docs/decisions/`.

### Recommended (not enforced yet)
- Branch protection on `main` (required status checks, no force-push).
- CI that runs lint/typecheck/tests on every PR.
- A PR template and/or Conventional Commit enforcement (commit style is inconsistent today).


## Documentation rules

- Any decision with a real trade-off (architecture, a hard-to-reverse library/service choice, data model, security trade-off) gets a new ADR under the ADR directory above.
- When work pauses mid-flight, update `docs/plans/HANDOFF.md` before stopping, not after.
- A change that alters architecture, env vars, commands, or deploy updates `AGENTS.md` and `.agents/CONTEXT.md` in the same change.
- Changing any "Workflow contract" rule updates every enforcement point in the same change, per that section above.
