#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="$ROOT_DIR/dotfiles"
SYSTEM_DIR="$ROOT_DIR/system"
BACKUP_DIR="$HOME/.local/state/omarchy-settings/backups/$(date +%Y%m%d-%H%M%S)"
GROUP=""

log() {
  printf '[omarchy-settings] %s\n' "$*"
}

fail() {
  printf '[omarchy-settings] ERROR: %s\n' "$*" >&2
  exit 1
}

has_cmd() {
  command -v "$1" >/dev/null 2>&1
}

backup_path() {
  local target="$1"

  if [ -e "$target" ] || [ -L "$target" ]; then
    local rel="${target#$HOME/}"
    local dest="$BACKUP_DIR/$rel"
    mkdir -p "$(dirname "$dest")"
    mv "$target" "$dest"
    log "backup: $target -> $dest"
  fi
}

backup_copy() {
  local target="$1"

  if [ -e "$target" ] || [ -L "$target" ]; then
    local rel="${target#$HOME/}"
    local dest="$BACKUP_DIR/$rel"
    mkdir -p "$(dirname "$dest")"
    cp -a "$target" "$dest"
    log "backup: $target -> $dest"
  fi
}

# Group of a dotfile (path relative to dotfiles/). Only used with --group.
dotfile_group() {
  local rel="$1" pat
  for pat in .config/hypr .config/omarchy .config/xdg-terminals.list; do
    if [[ "$rel" == "$pat" || "$rel" == "$pat"/* ]]; then echo defaults; return; fi
  done
  for pat in .zshrc .zprofile .bashrc .config/zsh .config/ghostty .config/foot .config/nvim .config/fastfetch .config/btop .config/git .config/lazygit .local/bin; do
    if [[ "$rel" == "$pat" || "$rel" == "$pat"/* ]]; then echo terminal; return; fi
  done
  for pat in .config/Code; do
    if [[ "$rel" == "$pat" || "$rel" == "$pat"/* ]]; then echo apps; return; fi
  done
  log "no group for $rel; treating it as defaults" >&2
  echo defaults
}

link_file() {
  local source="$1"
  local rel="${source#$DOTFILES_DIR/}"
  local target="$HOME/$rel"

  mkdir -p "$(dirname "$target")"

  if [ -L "$target" ] && [ "$(readlink "$target")" = "$source" ]; then
    log "ok: $target"
    return
  fi

  backup_path "$target"
  ln -s "$source" "$target"
  log "linked: $target -> $source"
}

ensure_zsh_login_shell() {
  if [ "${OMARCHY_SETTINGS_SET_SHELL:-1}" = "0" ]; then
    log "skipping login shell change"
    return
  fi

  local zsh_path="/usr/bin/zsh"
  local user_name current_shell

  if [ ! -x "$zsh_path" ]; then
    log "zsh not found at $zsh_path; skipping login shell change"
    return
  fi

  if [ -f /etc/shells ] && ! grep -Fxq "$zsh_path" /etc/shells; then
    log "$zsh_path is not listed in /etc/shells; skipping login shell change"
    return
  fi

  user_name="$(id -un)"
  current_shell="$(getent passwd "$user_name" | awk -F: '{print $7}')"

  if [ "$current_shell" = "$zsh_path" ]; then
    log "ok: login shell is already $zsh_path"
    return
  fi

  if [ -t 0 ]; then
    chsh -s "$zsh_path" "$user_name" || log "login shell change failed; run: chsh -s $zsh_path $user_name"
  elif has_cmd sudo && sudo -n true 2>/dev/null; then
    sudo chsh -s "$zsh_path" "$user_name" || log "login shell change failed; run: sudo chsh -s $zsh_path $user_name"
  else
    log "cannot change login shell non-interactively; run: chsh -s $zsh_path $user_name"
  fi
}

apply_theme() {
  if [ "${OMARCHY_SETTINGS_APPLY_THEME:-1}" = "0" ]; then
    log "skipping theme apply"
    return
  fi

  local theme_file="$ROOT_DIR/preferences/current-theme"

  if [ ! -f "$theme_file" ]; then
    return
  fi

  local theme
  theme="$(tr -d '\n' <"$theme_file")"

  if [ -z "$theme" ]; then
    return
  fi

  if has_cmd omarchy; then
    log "applying theme: $theme"
    omarchy theme set "$theme" || log "theme apply failed; continuing"
  fi
}

# Desktop file of an `omarchy default browser` name, only if it is installed.
browser_desktop_file() {
  local id dir
  case "$1" in
    chrome) id="google-chrome.desktop" ;;
    brave) id="brave-browser.desktop" ;;
    edge) id="microsoft-edge.desktop" ;;
    zen) id="zen.desktop" ;;
    *) id="$1.desktop" ;;
  esac
  for dir in "$HOME/.local/share/applications" /usr/share/applications; do
    if [ -f "$dir/$id" ]; then echo "$dir/$id"; return; fi
  done
}

# preferences/default-browser holds an `omarchy default browser` name (chrome, brave...).
# PDFs open in that browser too: Omarchy's document viewers are in packages/remove.txt.
apply_default_browser() {
  local pref_file="$ROOT_DIR/preferences/default-browser" browser desktop_id

  if [ "${OMARCHY_SETTINGS_DEFAULT_BROWSER:-1}" = "0" ]; then
    log "skipping default browser"
    return
  fi

  if [ ! -f "$pref_file" ] || ! has_cmd omarchy; then
    return
  fi

  browser="$(tr -d '\n' <"$pref_file")"
  [ -n "$browser" ] || return 0

  if [ "$(omarchy default browser)" != "$browser" ]; then
    # With the browser missing, `omarchy default browser` opens an interactive installer in a floating
    # terminal and returns at once; packages.sh (group defaults) installs it instead.
    if [ -z "$(browser_desktop_file "$browser")" ]; then
      log "default browser $browser is not installed; run ./packages.sh --group defaults first"
      return
    fi
    omarchy default browser "$browser" || { log "default browser failed; run: omarchy default browser $browser"; return; }
  fi

  # Plain `xdg-settings get` answers omarchy-browser.desktop (Omarchy's wrapper), not the browser itself.
  desktop_id="$(omarchy-cmd-default-browser 2>/dev/null || true)"
  if [ -z "$desktop_id" ]; then
    log "could not read the default browser; PDFs keep their current handler"
  elif [ "$(xdg-mime query default application/pdf)" != "$desktop_id" ]; then
    if xdg-mime default "$desktop_id" application/pdf; then log "PDFs open in: $desktop_id"; else log "could not set the PDF handler; run: xdg-mime default $desktop_id application/pdf"; fi
  else
    log "ok: default browser $browser"
  fi
}

ensure_btop_theme_link() {
  local target="$HOME/.config/btop/themes/current.theme"
  local source="$HOME/.config/omarchy/current/theme/btop.theme"

  mkdir -p "$(dirname "$target")"

  if [ -L "$target" ] && [ "$(readlink "$target")" = "$source" ]; then
    log "ok: $target"
    return
  fi

  backup_path "$target"
  ln -s "$source" "$target"
  log "linked: $target -> $source"
}

# Root-owned files (e.g. NetworkManager dispatcher scripts) can't be symlinks
# into $HOME, so they are copied into place with sudo when they differ.
install_system_files() {
  if [ "${OMARCHY_SETTINGS_SYSTEM:-1}" = "0" ] || [ ! -d "$SYSTEM_DIR" ]; then
    log "skipping system files"
    return
  fi

  local source target

  while IFS= read -r -d '' source; do
    target="${source#$SYSTEM_DIR}"

    if [ -f "$target" ] && cmp -s "$source" "$target"; then
      log "ok: $target"
      continue
    fi

    if [ -t 0 ] || sudo -n true 2>/dev/null; then
      if sudo install -D -o root -g root -m "$(stat -c %a "$source")" "$source" "$target"; then
        log "installed: $target"
      else
        log "install failed: $target"
      fi
    else
      log "cannot install $target non-interactively; run: sudo install -D -m 755 $source $target"
    fi
  done < <(find "$SYSTEM_DIR" -type f -print0 | sort -z)
}

# LibreOffice's splash never closes under Hyprland. Patch only the Logo line so
# the rest of the package-owned sofficerc keeps tracking upstream.
ensure_libreoffice_no_splash() {
  local rc_file="/etc/libreoffice/sofficerc"

  if [ "${OMARCHY_SETTINGS_SYSTEM:-1}" = "0" ] || [ ! -f "$rc_file" ]; then
    return
  fi

  if ! grep -q '^Logo=1$' "$rc_file"; then
    log "ok: LibreOffice splash is disabled"
    return
  fi

  if [ -t 0 ] || sudo -n true 2>/dev/null; then
    if sudo sed -i 's/^Logo=1$/Logo=0/' "$rc_file"; then
      log "patched: $rc_file (Logo=0)"
    else
      log "patch failed: $rc_file"
    fi
  else
    log "cannot patch $rc_file non-interactively; run: sudo sed -i 's/^Logo=1\$/Logo=0/' $rc_file"
  fi
}

# $1: all (default), desktop (hyprland + shell) or terminal
reload_desktop() {
  local what="${1:-all}"

  if [ "${OMARCHY_SETTINGS_RELOAD_DESKTOP:-1}" = "0" ]; then
    log "skipping desktop reload"
    return
  fi

  if [ "$what" != "terminal" ] && has_cmd hyprctl; then
    hyprctl reload || true
    hyprctl configerrors || true
  fi

  if has_cmd omarchy; then
    if [ "$what" != "terminal" ]; then
      omarchy restart shell || true   # la barra y el launcher ahora son el Omarchy shell (ya no hay waybar/walker)
    fi
    if [ "$what" != "desktop" ]; then
      omarchy restart terminal || true
    fi
  fi
}

usage() {
  echo "usage: install.sh [--group defaults|terminal|apps]"
}

main() {
  while [ $# -gt 0 ]; do
    case "$1" in
      --group)
        [ $# -ge 2 ] || { usage >&2; exit 1; }
        GROUP="$2"
        shift 2
        ;;
      -h|--help) usage; exit 0 ;;
      *) usage >&2; exit 1 ;;
    esac
  done

  case "$GROUP" in
    ""|defaults|terminal|apps) ;;
    *) usage >&2; fail "unknown group: $GROUP" ;;
  esac

  [ -d "$DOTFILES_DIR" ] || fail "missing dotfiles directory: $DOTFILES_DIR"

  if ! has_cmd omarchy; then
    log "omarchy command not found; continuing with dotfile links only"
  fi

  log "installing${GROUP:+ group $GROUP} from $ROOT_DIR"

  while IFS= read -r -d '' file; do
    if [ -n "$GROUP" ] && [ "$(dotfile_group "${file#"$DOTFILES_DIR"/}")" != "$GROUP" ]; then
      continue
    fi
    link_file "$file"
  done < <(find "$DOTFILES_DIR" -type f -print0 | sort -z)

  case "$GROUP" in
    "")
      install_system_files
      ensure_libreoffice_no_splash
      ensure_zsh_login_shell
      apply_theme
      apply_default_browser
      ensure_btop_theme_link
      reload_desktop
      ;;
    defaults)
      install_system_files
      ensure_libreoffice_no_splash
      apply_theme
      apply_default_browser
      reload_desktop desktop
      ;;
    terminal)
      ensure_zsh_login_shell
      ensure_btop_theme_link
      reload_desktop terminal
      ;;
    apps) ;;
  esac

  log "done"
}

main "$@"
