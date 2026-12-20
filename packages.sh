#!/usr/bin/env bash
# packages.sh: instala lo que hay que descargar antes de enlazar los dotfiles (install.sh).
#   packages/pacman.txt   paquetes de los repos (incluye el de Omarchy) que agregué encima de Omarchy
#   packages/aur.txt      paquetes de AUR
#   packages/artcraft.txt apps de ArtCraft: del repo de pacman [artcraft]; sin ese repo, sus paquetes <app>-bin (Omarchy o AUR)
#   packages/webapps.txt  web apps (nombre|url|ícono); Slack va como web app, no la app nativa
#   packages/remove.txt   lo que trae Omarchy y no quiero: paquetes y web apps (webapp:<nombre>); se desinstala
#   packages/vscode-extensions.txt  extensiones de VS Code (code --install-extension; grupo apps)
#   + arte de pokemon-colorscripts para pokefetch (pokémon + fastfetch al abrir la terminal; solo texto, sin código)
#   + servicios de usuario que tienen que quedar habilitados
# Sin flags instala todo. Por grupo (lo usa omarchy-loren/setup.sh):
#   ./packages.sh --group defaults|terminal|apps   instala solo ese grupo
#   ./packages.sh --list defaults|terminal|apps    muestra qué instalaría (no instala ni pide sudo)
#   packages/defaults.txt y packages/terminal.txt definen esos dos grupos; apps = el resto de pacman.txt + aur.txt
#   + artcraft.txt + webapps.txt + vscode-extensions.txt + remove.txt. defaults habilita owed/bt-agent; terminal clona el arte de pokémon.
# Idempotente: lo que ya está se saltea. Las listas se regeneran con: ./packages.sh --export (remove.txt no: va a mano)
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PKG_DIR="$ROOT_DIR/packages"
# Apps de ArtCraft: vienen del repo [artcraft] (getartcraft.com), que una instalación nueva no tiene.
ARTCRAFT_RE='^ai\.storyteller\.'
ARTCRAFT_BIN_RE='^[a-z]+craft-bin$'
ARTCRAFT_REPO_URL="https://getartcraft.com"
# Paquetes propios de esta máquina (CPU, GPU, kernel, firmware) o de la instalación de Omarchy: no se exportan.
MACHINE_PKGS="amd-ucode intel-ucode linux efibootmgr fwupd lib32-vulkan-radeon vulkan-radeon omarchy omarchy-keyring omarchy-settings sudo"
USER_SERVICES="owed bt-agent"
SERVICES_defaults="owed bt-agent"
NATIVE_INSTEAD_OF_WEBAPP="slack-desktop slack-electron"

log() { printf '[packages] %s\n' "$*"; }
list() { grep -v '^\s*#' "$1" | grep -v '^\s*$' || true; }

export_lists() {
  local base
  base=$(cat "${OMARCHY_PATH:-/usr/share/omarchy}"/install/omarchy-{base,other}.packages 2>/dev/null \
    | sed 's/#.*//' | tr -s ' \t' '\n' | grep -v '^$' | sort -u)
  local repo
  # pacman -Qm compara contra los repos: si uno de terceros tiene la base inconsistente, se queja por stderr.
  repo=$(comm -23 <(pacman -Qqe | sort) <(printf '%s\n' "$base") \
    | comm -23 - <(pacman -Qqem 2>/dev/null | sort) \
    | grep -vxF -f <(tr ' ' '\n' <<<"$MACHINE_PKGS"))
  local aur
  aur=$(pacman -Qqem 2>/dev/null | sort)
  grep -vE "$ARTCRAFT_RE|$ARTCRAFT_BIN_RE" <<<"$repo" >"$PKG_DIR/pacman.txt" || true
  grep -vE "$ARTCRAFT_BIN_RE" <<<"$aur" >"$PKG_DIR/aur.txt" || true
  # Una app de ArtCraft instalada como <app>-bin se guarda con su nombre del repo [artcraft].
  { grep -E "$ARTCRAFT_RE" <<<"$repo"; grep -hE "$ARTCRAFT_BIN_RE" <<<"$repo"$'\n'"$aur" | sed 's/^/ai.storyteller./; s/-bin$//'; } \
    | sort -u >"$PKG_DIR/artcraft.txt" || true
  log "exportado: $(wc -l <"$PKG_DIR/pacman.txt") de repos, $(wc -l <"$PKG_DIR/aur.txt") de AUR, $(wc -l <"$PKG_DIR/artcraft.txt") de ArtCraft"
  # local.* son extensiones que instala Omarchy (tema), no están en el marketplace.
  if command -v code >/dev/null; then
    code --list-extensions | grep -v '^local\.' | sort >"$PKG_DIR/vscode-extensions.txt"
    log "exportado: $(wc -l <"$PKG_DIR/vscode-extensions.txt") extensiones de VS Code"
  fi
}

# yay compila AUR un buen rato y recién al final instala con sudo: si la contraseña se venció en el medio,
# falla todo lo de AUR. Pide sudo una vez al principio y lo mantiene vivo hasta que termina el script.
keep_sudo() {
  if ! sudo -v; then
    log "sin sudo no se puede instalar; corré ./packages.sh desde una terminal"
    exit 1
  fi
  while kill -0 "$$" 2>/dev/null; do sudo -n true 2>/dev/null; sleep 50; done &
}

# Paquetes de un grupo, uno por línea. defaults/terminal salen de su lista; apps es lo que no está en ninguna de las dos.
group_pkgs() {
  case "$1" in
    defaults|terminal) list "$PKG_DIR/$1.txt" ;;
    apps)
      { list "$PKG_DIR/pacman.txt"; list "$PKG_DIR/aur.txt"; } \
        | grep -vxF -f <({ list "$PKG_DIR/defaults.txt"; list "$PKG_DIR/terminal.txt"; } | sed '$a\') || true ;;
  esac
}

# Reparte los paquetes de un grupo en repo (repo) y AUR (aur): AUR si está en aur.txt, si no repos.
split_group() {
  local pkg
  repo=() aur=()
  while IFS= read -r pkg; do
    [[ -z "$pkg" ]] && continue
    if list "$PKG_DIR/aur.txt" | grep -qxF "$pkg"; then aur+=("$pkg"); else repo+=("$pkg"); fi
  done < <(group_pkgs "$1")
}

install_packages() {
  if [[ -n "${1:-}" ]]; then
    split_group "$1"
  else
    mapfile -t repo < <(list "$PKG_DIR/pacman.txt")
    mapfile -t aur < <(list "$PKG_DIR/aur.txt")
  fi
  if ((${#repo[@]})); then
    log "repos: ${#repo[@]} paquetes"
    omarchy pkg add "${repo[@]}"
  fi
  if ((${#aur[@]})); then
    log "AUR: ${#aur[@]} paquetes"
    omarchy pkg aur add "${aur[@]}" || log "algunos de AUR fallaron; reintentá con: omarchy pkg aur add <paquete>"
  fi
}

# Nombre del paquete -bin (Omarchy o AUR) de una app de ArtCraft: ai.storyteller.wordcraft -> wordcraft-bin.
artcraft_bin() { printf '%s-bin\n' "${1#ai.storyteller.}"; }

# Apps de artcraft.txt que el repo [artcraft] instalaría: las que ya están como <app>-bin chocan con su versión del repo.
artcraft_from_repo() {
  local app
  while IFS= read -r app; do
    pacman -Q "$(artcraft_bin "$app")" >/dev/null 2>&1 || echo "$app"
  done < <(list "$PKG_DIR/artcraft.txt")
}

# El repo [artcraft] trae los binarios listos: un solo pacman, lo más rápido. Sin ese repo (instalación nueva)
# van los <app>-bin, también precompilados: GridCraft y WordCraft del repo de Omarchy, el resto de AUR (ADR 0005).
install_artcraft() {
  local apps app bin repo_bins=() aur_bins=()
  mapfile -t apps < <(list "$PKG_DIR/artcraft.txt")
  ((${#apps[@]})) || return 0
  if pacman -Sl artcraft >/dev/null 2>&1; then
    # pacman --noconfirm aborta ante ese choque: la app que ya está como <app>-bin se deja como está.
    local from_repo
    mapfile -t from_repo < <(artcraft_from_repo)
    ((${#from_repo[@]} < ${#apps[@]})) && log "ArtCraft: las que ya están como -bin se dejan (para pasar a [artcraft]: omarchy pkg drop <app>-bin)"
    ((${#from_repo[@]})) || return 0
    log "ArtCraft: ${#from_repo[@]} apps del repo [artcraft]"
    omarchy pkg add "${from_repo[@]}" || log "algunas de ArtCraft fallaron; reintentá con: omarchy pkg add <app>"
    return 0
  fi
  for app in "${apps[@]}"; do
    bin=$(artcraft_bin "$app")
    if pacman -Si "$bin" >/dev/null 2>&1; then repo_bins+=("$bin"); else aur_bins+=("$bin"); fi
  done
  log "repo [artcraft] no configurado ($ARTCRAFT_REPO_URL): ArtCraft con paquetes -bin"
  if ((${#repo_bins[@]})); then
    omarchy pkg add "${repo_bins[@]}" || log "algunos de ArtCraft fallaron; reintentá con: omarchy pkg add <app>-bin"
  fi
  if ((${#aur_bins[@]})); then
    omarchy pkg aur add "${aur_bins[@]}" || log "algunos de ArtCraft fallaron; reintentá con: omarchy pkg aur add <app>-bin"
  fi
}

install_webapps() {
  local name url icon
  # shellcheck disable=SC2086
  omarchy pkg drop $NATIVE_INSTEAD_OF_WEBAPP || true
  while IFS='|' read -r name url icon; do
    [[ -z "$name" || "$name" == \#* ]] && continue
    if grep -qs "omarchy-launch-webapp \"$url\"" "$HOME/.local/share/applications/$name.desktop"; then
      log "ok: web app $name"
    else
      omarchy webapp install "$name" "$url" "$icon"
      log "web app: $name -> $url"
    fi
  done <"$PKG_DIR/webapps.txt"
}

# Va después de instalar, así ArtCraft ya está cuando se saca lo de Omarchy. Chrome está en el grupo defaults:
# si se corre --group apps sin defaults antes, chromium se deja para no quedar sin navegador.
remove_unwanted() {
  local item pkgs=()
  [[ -f "$PKG_DIR/remove.txt" ]] || return 0
  while IFS= read -r item; do
    case "$item" in
      webapp:*)
        if grep -qs '^Exec=.*omarchy-\(launch-webapp\|webapp-handler\)' "$HOME/.local/share/applications/${item#webapp:}.desktop"; then
          if omarchy webapp remove "${item#webapp:}"; then log "web app quitada: ${item#webapp:}"
          else log "no pude quitar el web app ${item#webapp:}; reintentá con: omarchy webapp remove ${item#webapp:}"; fi
        fi
        ;;
      chromium)
        if command -v google-chrome-stable >/dev/null; then pkgs+=("$item")
        else log "chromium se queda: falta Chrome (corré ./packages.sh --group defaults)"; fi
        ;;
      *) pkgs+=("$item") ;;
    esac
  done < <(list "$PKG_DIR/remove.txt")
  if ((${#pkgs[@]})); then
    log "desinstalando lo que sobre de: ${pkgs[*]}"
    omarchy pkg drop "${pkgs[@]}" || log "no pude desinstalar todo; reintentá con: omarchy pkg drop <paquete>"
  fi
}

install_vscode_extensions() {
  local ext installed
  if ! command -v code >/dev/null; then
    log "VS Code no está instalado; se saltean las extensiones"
    return
  fi
  installed=$(code --list-extensions | tr '[:upper:]' '[:lower:]')
  while IFS= read -r ext; do
    if grep -qxF "${ext,,}" <<<"$installed"; then
      log "ok: extensión $ext"
    else
      code --install-extension "$ext" >/dev/null && log "extensión: $ext" \
        || log "no pude instalar la extensión $ext"
    fi
  done < <(list "$PKG_DIR/vscode-extensions.txt")
}

install_pokemon_art() {   # lo usa ~/.local/bin/pokefetch (dotfiles); son archivos de texto ANSI, no se ejecuta nada
  local dst="$HOME/.local/share/pokemon-colorscripts"
  if [[ -d "$dst/.git" ]]; then
    log "ok: arte de pokémon"
  else
    git clone -q --depth 1 https://gitlab.com/phoneybadger/pokemon-colorscripts.git "$dst" \
      && log "arte de pokémon en $dst" || log "no pude clonar pokemon-colorscripts"
  fi
}

enable_services() {
  local svc
  for svc in ${1:-$USER_SERVICES}; do
    if systemctl --user cat "$svc.service" >/dev/null 2>&1; then
      systemctl --user enable --now "$svc.service" >/dev/null 2>&1 && log "ok: servicio $svc" \
        || log "no pude habilitar $svc; probá: systemctl --user enable --now $svc"
    else
      log "servicio $svc no instalado todavía; se saltea"
    fi
  done
}

check_group() {
  case "${1:-}" in
    defaults|terminal|apps) ;;
    *) usage; exit 1 ;;
  esac
}

usage() { sed -n '2,16p' "$0" | sed 's/^# \{0,1\}//'; }

list_group() {
  local pkg
  check_group "${1:-}"
  group_pkgs "$1"
  case "$1" in
    defaults) echo "# servicios: $SERVICES_defaults" ;;
    terminal) echo "# arte de pokémon: pokemon-colorscripts" ;;
    apps)
      while IFS='|' read -r name _; do
        [[ -z "$name" || "$name" == \#* ]] || echo "# web app: $name"
      done <"$PKG_DIR/webapps.txt"
      if pacman -Sl artcraft >/dev/null 2>&1; then artcraft_from_repo | sed 's/^/# ArtCraft (repo [artcraft]): /'
      else list "$PKG_DIR/artcraft.txt" | while IFS= read -r app; do echo "# ArtCraft (sin repo [artcraft]): $(artcraft_bin "$app")"; done; fi
      list "$PKG_DIR/vscode-extensions.txt" | sed 's/^/# extensión de VS Code: /'
      if [[ -f "$PKG_DIR/remove.txt" ]]; then list "$PKG_DIR/remove.txt" | sed "s/^/# se desinstala: /"; fi
      ;;
  esac
}

install_group() {
  check_group "${1:-}"
  keep_sudo
  install_packages "$1"
  case "$1" in
    defaults) enable_services "$SERVICES_defaults" ;;
    terminal) install_pokemon_art ;;
    apps) install_artcraft; install_webapps; install_vscode_extensions; remove_unwanted ;;
  esac
  log "listo ($1)"
}

case "${1:-}" in
  --export) export_lists ;;
  --list) list_group "${2:-}" ;;
  --group) install_group "${2:-}" ;;
  "") keep_sudo; install_packages; install_artcraft; install_webapps; install_vscode_extensions; remove_unwanted; install_pokemon_art; enable_services; log "listo" ;;
  *) usage; exit 1 ;;
esac
