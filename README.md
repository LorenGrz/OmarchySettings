# OmarchySettings

A shareable Omarchy setup: the user override layer (Hyprland, shell, terminal, editors, scripts and package lists) that turns a fresh Omarchy install into this desktop. Nothing personal lives here: identity and machine-specific settings go in optional local files (see "Personal overrides" below), kept by the author in a separate private repo, `omarchy-loren`.

This repository is intentionally a **user override layer** on top of Omarchy. It does not copy every Omarchy default file. It stores only the files that are different from the stock Omarchy configuration or that are personal user files.

That design matters: Omarchy can keep updating its defaults, while this repo only reapplies my actual preferences.

## Quick Install

On a fresh Omarchy machine:

```bash
mkdir -p ~/projects/omarchy
git clone https://github.com/LorenGrz/OmarchySettings.git ~/projects/omarchy/settings
cd ~/projects/omarchy/settings
./packages.sh   # first: everything that has to be downloaded (asks for sudo once and keeps it alive)
./install.sh    # then: link the dotfiles
```

Both scripts also take `--group defaults|terminal|apps` to run one slice only (used by the module-based `setup.sh`
of the private `omarchy-loren` repo); without it they do everything, exactly as above:

```bash
./packages.sh --list terminal      # show what the group would install (no install, no sudo)
./packages.sh --group terminal     # install only that group's packages
./install.sh --group terminal      # link/apply only that group
```

- `defaults`: Hyprland/Omarchy dotfiles (`.config/hypr`, `.config/omarchy`, `xdg-terminals.list`), `system/`, LibreOffice splash patch (only if it is installed), theme, default browser (`preferences/default-browser`, also opens PDFs), shell reload; packages in `packages/defaults.txt`; enables `owed` and `bt-agent`.
- `terminal`: shell/CLI dotfiles (`.zshrc`, `.zprofile`, `.bashrc`, ghostty, foot, nvim (LazyVim), fastfetch, btop, git, lazygit, `.local/bin`), login shell, btop theme link, terminal restart; packages in `packages/terminal.txt`; Pokémon art.
- `apps`: `.config/Code`; every package in `pacman.txt`/`aur.txt` not listed in the two files above, plus the ArtCraft apps, web apps, VS Code extensions and the removals in `remove.txt`.

A dotfile outside those lists is treated as `defaults` (with a log line). New packages exported with `--export` fall into `apps`.

After running the scripts, the tracked files in this repo are symlinked into `~/.config`.

On the author's machines the whole sequence is driven by the `setup.sh` of a separate private repo (`omarchy-loren`),
which also restores the personal overrides below; this repo is one of its steps.

## Personal overrides

This repo is public, so it holds no names, emails, employer URLs or machine layouts. Those go in optional local
files that the tracked configs load only if they exist (none of them is created or linked by `install.sh`):

| File | Loaded by | Typical content |
|---|---|---|
| `~/.config/hypr/local.lua` | last line of `hypr/hyprland.lua` | `hl.monitor(...)` rules for this machine's outputs (laptop panel scale, where an external monitor sits), keybindings to private web apps (`o.bind(...)`) |
| `~/.config/git/config.local` | `[include]` at the end of `git/config` | `[user]` name and email |

Example `~/.config/hypr/local.lua`:

```lua
-- Output names and modes: hyprctl monitors all
hl.monitor({ output = "<laptop-output>", mode = "highres", position = "0x0", scale = 1 })
hl.monitor({ output = "<external-output>", mode = "preferred", position = "auto-right", scale = 1 })
o.bind("SUPER + SHIFT + J", "Jira", { webapp = "https://<your-site>.atlassian.net/jira", focus = true })
```

`~/.config/git/config` is a symlink into this repo, so `git config --global ...` writes into the tracked file:
put identity in `config.local` with `git config --file ~/.config/git/config.local user.email ...` instead. The same
applies to VS Code: extensions that save connections into `settings.json` (e.g. PostgreSQL) write into the repo, so
check `git diff` before committing.

## Packages

`packages.sh` installs, in order:

- `packages/pacman.txt`: packages from the Arch and Omarchy repos that I added on top of Omarchy (`omarchy pkg add`);
- `packages/aur.txt`: AUR packages (`omarchy pkg aur add`);
- `packages/artcraft.txt`: ArtCraft apps by their `[artcraft]` name (`ai.storyteller.*`). Installed from the third-party `[artcraft]` pacman repo (getartcraft.com) when it is configured, the fastest path; otherwise as `<app>-bin` from the Omarchy repo or the AUR. `--export` keeps them out of `pacman.txt` and `aur.txt` ([ADR 0005](docs/decisions/0005-artcraft-repo-first.md));
- `packages/webapps.txt`: web apps as `name|url|icon` (`omarchy webapp install`). Slack goes here on purpose: the web app instead of the native client, which is removed if present;
- `packages/vscode-extensions.txt`: VS Code extensions (`code --install-extension`, skipped if VS Code is missing). `--export` refreshes it and leaves out `local.*` (the Omarchy theme extension, not on the marketplace);
- `packages/remove.txt`: what Omarchy ships that this setup replaces, removed after the installs above (`omarchy pkg drop`; `webapp:<name>` lines go through `omarchy webapp remove`). Kept by hand: `--export` does not touch it ([ADR 0003](docs/decisions/0003-remove-list.md));
- the Pokémon art for `pokefetch` (`pokemon-colorscripts`, plain ANSI text cloned into `~/.local/share/pokemon-colorscripts`);
- user services that must be enabled (`owed`, `bt-agent`).

Run it from a real terminal: it asks for the sudo password once at the start and keeps it alive, because yay builds
AUR packages for a long time and only installs them (with sudo) at the end. If it ran without a terminal and the AUR
install failed, the built packages are still in yay's cache:
`sudo pacman -U --needed $(ls ~/.cache/yay/*/*.pkg.tar.zst | grep -v -- '-debug-')`.

It is idempotent. Refresh the lists from the current machine with `./packages.sh --export` (it leaves out what
Omarchy already installs and machine-specific packages such as microcode, kernel, GPU drivers and firmware).

## Restricted Install

If you are running from a restricted shell, a container, Codex, or any environment where desktop reloads or `dconf` writes may fail, run only the dotfile linking step:

```bash
OMARCHY_SETTINGS_APPLY_THEME=0 OMARCHY_SETTINGS_DEFAULT_BROWSER=0 OMARCHY_SETTINGS_RELOAD_DESKTOP=0 ./install.sh
```

This still installs the dotfiles, but skips:

- `omarchy theme set`;
- `omarchy default browser` and the `application/pdf` handler (`xdg-mime`);
- `hyprctl reload`;
- `omarchy restart shell` (bar and launcher; Omarchy no longer ships waybar/walker restarts);
- `omarchy restart terminal`.

## Terminal: pokefetch

Every new terminal (`.zshrc` / `.bashrc`) runs `~/.local/bin/pokefetch`: a random Pokémon on the left and fastfetch
on the right (`dotfiles/.config/fastfetch/config.jsonc`).

- The Pokémon size follows the terminal: large if it fits next to fastfetch, small otherwise, none on narrow terminals.
  1 in 32 is shiny. `pokefetch pikachu` shows a specific one.
- fastfetch shows OS, kernel, uptime, packages, shell, terminal, Hyprland, the Omarchy theme, CPU (+ temp), GPU, RAM,
  disk, battery, IP, and AI usage.
- AI usage comes from `~/.local/bin/ai-usage`: Claude Code and Codex tokens for today / this month, computed with `jq`
  from the local logs (`~/.claude/projects`, `~/.codex/sessions`) and cached 5 minutes in `~/.cache/pokefetch`, so
  opening a terminal never waits. If [ccusage](https://github.com/ryoppippi/ccusage) is installed (`npm i -g ccusage`)
  it also shows today's cost in USD.

This replaces the old `arTTY -r -s -m pokemon` line (arTTY is not in the Arch repos nor the AUR).

## Manual Steps Left

Things the scripts do not do, learned on the last fresh install:

- `uv` installed by its official installer creates `~/.local/bin/env`; the shell rc files only source it if it exists.
- Claude Code plugins are installed from inside Claude: e.g. image thumbnails for pasted images in kitty/Ghostty,
  `/plugin install paste-preview --marketplace alan890104/claude-code-paste-preview`.
- The Omarchy shell may rewrite `~/.config/omarchy/shell.json` (it is a symlink into this repo): check `git diff`
  before committing and restore it if it was not an intentional change.
- Log out and back in after the first `install.sh` so zsh becomes the login shell.

## What The Installer Does

`install.sh` performs these steps:

1. Finds the repository root.
2. Reads every file inside `dotfiles/`.
3. Maps each file to the equivalent path under `$HOME`.
4. Backs up any existing target file before replacing it.
5. Creates a symlink from `~/.config/...` to the repo file.
6. Sets the login shell to `/usr/bin/zsh` when possible.
7. Applies the preferred Omarchy theme from `preferences/current-theme`.
8. Sets the default browser from `preferences/default-browser` (skipped with a log line if it is not installed) and makes it the `application/pdf` handler.
9. Creates the dynamic btop theme symlink.
10. Reloads Hyprland and restarts Waybar/Walker/terminal when possible.

Since Omarchy quattro, Hyprland is configured natively in Lua (`~/.config/hypr/hyprland.lua`) instead of sourced `.conf` files. It `require()`s `hypr.monitors`, `hypr.input`, `hypr.bindings`, and `hypr.looknfeel` by module name, so simply symlinking the matching `.lua` files into `~/.config/hypr/` is enough — no explicit sourcing step is needed anymore.

The script is idempotent: running it again should not duplicate symlinks or overwrite repo files.

## Backup Behavior

Before replacing an existing file, the installer moves it to:

```bash
~/.local/state/omarchy-settings/backups/YYYYMMDD-HHMMSS/
```

Example:

```bash
~/.local/state/omarchy-settings/backups/20260706-233245/.config/hypr/bindings.conf
```

To restore a file manually, copy it from the backup path back to its original location.

## What Is Included

Current tracked user differences:

```text
dotfiles/.bashrc
dotfiles/.config/btop/btop.conf
dotfiles/.config/Code/User/keybindings.json
dotfiles/.config/Code/User/settings.json
dotfiles/.config/Code/User/tasks.json
dotfiles/.config/git/config
dotfiles/.config/ghostty/config
dotfiles/.config/lazygit/config.yml
dotfiles/.config/nvim/ (LazyVim config, whole folder)
dotfiles/.config/hypr/bindings.lua
dotfiles/.config/hypr/input.lua
dotfiles/.config/hypr/looknfeel.lua
dotfiles/.config/hypr/monitors.lua
dotfiles/.config/omarchy/branding/about.txt
dotfiles/.config/omarchy/branding/screensaver.txt
dotfiles/.config/omarchy/hooks/post-update.d/apply-omarchy-settings
dotfiles/.config/omarchy/hooks/post-update.d/update-codex
dotfiles/.config/xdg-terminals.list
dotfiles/.zprofile
dotfiles/.zshrc
preferences/current-theme
preferences/default-browser
packages/remove.txt
system/etc/NetworkManager/dispatcher.d/90-captive-portal
```

These cover:

- zsh login and interactive shell behavior;
- zsh syntax highlighting, autosuggestions, starship, zoxide, fzf and Omarchy shell helpers;
- Ghostty launching zsh directly;
- VS Code integrated terminal defaulting to zsh;
- VS Code settings, keybindings and extensions list;
- Hyprland keyboard shortcuts;
- Hyprland input preferences;
- Hyprland window gaps, borders, dimming and opacity preferences;
- monitor scaling;
- btop preferences;
- Git preferences;
- Omarchy branding text;
- Omarchy post-update hook for re-applying these overrides after updates;
- Omarchy post-update hook for keeping Codex CLI current;
- Omarchy theme hook;
- current theme preference: `catppuccin`;
- captive portal handling: a NetworkManager dispatcher script that, when a Wi-Fi network needs a login page, temporarily swaps Omarchy's pinned Cloudflare DNS for the network's DHCP DNS, opens the portal in the default browser, and restores Cloudflare once connectivity is full (logs: `journalctl -t captive-portal`).

Files under `system/` are root-owned and live outside `$HOME`, so the installer copies them into place with `sudo` (only when they differ) instead of symlinking them. Skip that step with `OMARCHY_SETTINGS_SYSTEM=0`.

The installer also sets `Logo=0` in `/etc/libreoffice/sofficerc`, because LibreOffice's splash window stays stuck on screen under Hyprland. Only that line is patched so the package-owned file keeps receiving upstream changes.

## What Is Not Included

This repo deliberately excludes:

- browser profiles;
- app caches;
- databases;
- credentials;
- sessions;
- tokens;
- generated Omarchy theme output in `~/.config/omarchy/current/theme`;
- files that are identical to Omarchy defaults.

## How It Works With Omarchy

Omarchy owns the defaults under:

```bash
~/.local/share/omarchy/
```

This repo never edits that directory.

Hyprland is configured to load Omarchy defaults first and personal overrides afterward. That means the effective order is:

```text
Omarchy defaults
Omarchy current theme
Personal overrides from this repo
Runtime toggles
```

Omarchy updates can safely update `~/.local/share/omarchy/` because this repo never edits that directory. Personal files live under `~/.config` and are installed as symlinks. If an Omarchy migration recreates a tracked config file, the `post-update.d/apply-omarchy-settings` hook runs `install.sh` again in a conservative mode to restore the symlinks without reapplying themes, resetting the default browser or changing the login shell.

The important override files are:

```bash
~/.config/hypr/monitors.lua
~/.config/hypr/input.lua
~/.config/hypr/bindings.lua
~/.config/hypr/looknfeel.lua
```

Those are symlinked to:

```bash
~/projects/omarchy/settings/dotfiles/.config/hypr/
```

## Updating This Repo After Local Changes

If you change settings on your machine and want to save them back into this repo, compare against Omarchy defaults first.

Useful comparisons:

```bash
diff -qr ~/.local/share/omarchy/config/hypr ~/.config/hypr
diff -qr ~/.local/share/omarchy/config/btop ~/.config/btop
diff -qr ~/.local/share/omarchy/config/git ~/.config/git
```

Then copy only meaningful user changes into `dotfiles/`.

Since installed files are symlinks, editing a tracked config usually edits the repo directly. After changing something:

```bash
cd ~/projects/omarchy/settings
git status
git diff
git add .
git commit -m "Update Omarchy settings"
git push
```

## Validating Changes

After changing Hyprland config:

```bash
hyprctl reload
hyprctl configerrors
```

After changing Waybar or Walker config, if those are added later:

```bash
omarchy restart waybar
omarchy restart walker
```

## Manual Theme Change

The preferred theme is stored in:

```bash
preferences/current-theme
```

To change it:

```bash
printf 'catppuccin\n' > preferences/current-theme
git add preferences/current-theme
git commit -m "Change Omarchy theme"
git push
```

Then run:

```bash
./install.sh
```

## Design Rule

Do not version Omarchy defaults unless they are intentionally changed.

When in doubt:

```bash
diff -qr ~/.local/share/omarchy/config/<component> ~/.config/<component>
```

If there is no difference, do not add that component to this repo.
