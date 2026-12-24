# If not running interactively, keep only login/session environment.
export OMARCHY_PATH="/usr/share/omarchy"
export PATH="$OMARCHY_PATH/bin:$PATH:$HOME/.local/bin"
export PNPM_HOME="$HOME/.local/share/pnpm"
export PATH="$PNPM_HOME/bin:$PATH"
# SDK de Android (sin Android Studio): uno solo, en $HOME (el paquete android-sdk-cmdline-tools-latest crea otro en /opt).
if [[ -d "$HOME/Android/Sdk" ]]; then
  export ANDROID_HOME="$HOME/Android/Sdk" ANDROID_SDK_ROOT="$HOME/Android/Sdk"
  export PATH="$PATH:$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$ANDROID_HOME/cmdline-tools/latest/bin"
fi
[ -f "$HOME/.local/bin/env" ] && . "$HOME/.local/bin/env"

[[ $- != *i* ]] && return

alias code="code --disable-features=WebRtcPipeWireCapturer"

# Omarchy defaults adapted for zsh.
export SUDO_EDITOR="$EDITOR"
export BAT_THEME=ansi
export MANROFFOPT="-c"
export MANPAGER="sh -c 'col -bx | bat -l man -p'"

[[ -t 1 ]] && command -v pokefetch >/dev/null 2>&1 && pokefetch

# Prefer colored output in interactive CLI tools.
export CLICOLOR=1
export CLICOLOR_FORCE=1
export COLORTERM=truecolor
export FORCE_COLOR=1
export npm_config_color=always
export pnpm_config_color=always
export LESS='-R'
export GREP_COLORS='ms=01;38;5;203:mc=01;38;5;203:sl=:cx=:fn=38;5;111:ln=38;5;245:bn=38;5;245:se=38;5;245'
export GCC_COLORS='error=01;38;5;203:warning=01;38;5;214:note=01;38;5;111:caret=01;37:locus=01:quote=01'
export ELECTRON_OZONE_PLATFORM_HINT=x11

alias grep='grep --color=auto'
alias egrep='egrep --color=auto'
alias fgrep='fgrep --color=auto'
alias diff='diff --color=auto'
alias ip='ip --color=auto'

if command -v eza >/dev/null 2>&1; then
  alias ls='eza -lh --group-directories-first --icons=auto'
  alias lsa='ls -a'
  alias ll='ls -lah --icons=auto'
  alias lt='eza --tree --level=2 --long --icons --git'
  alias lta='lt -a'
else
  alias ls='ls --color=auto'
  alias ll='ls -lah --color=auto'
fi

alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias c='opencode'
alias cx='printf "\033[2J\033[3J\033[H" && claude --permission-mode bypassPermissions'
# Claude no persiste el trust de $HOME: arrancar desde ~/projects (ya trusted)
claude() { [[ $PWD == $HOME && -d ~/projects ]] && cd ~/projects; command claude "$@"; }
alias d='docker'
alias r='rails'
alias t='tmux attach || tmux new -s Work'
alias g='git'
alias gcm='git commit -m'
alias gcam='git commit -a -m'
alias gcad='git commit -a --amend'

n() { if [ "$#" -eq 0 ]; then command nvim .; else command nvim "$@"; fi; }
open() { xdg-open "$@" >/dev/null 2>&1 & }

for f in "$OMARCHY_PATH"/default/bash/fns/*(N); do
  source "$f"
done

codex-sudo-on() {
  local rule_file="/etc/sudoers.d/codex-temporal"
  local rule="$(id -un) ALL=(ALL) NOPASSWD: ALL"

  printf "%s\n" "$rule" | sudo tee "$rule_file" >/dev/null
  sudo chmod 0440 "$rule_file"

  if sudo visudo -cf "$rule_file" >/dev/null; then
    printf "Codex sudo temporal activado: %s\n" "$rule_file"
  else
    sudo rm -f "$rule_file"
    printf "La regla sudoers no paso validacion y fue removida.\n" >&2
    return 1
  fi
}

codex-sudo-off() {
  sudo rm -f /etc/sudoers.d/codex-temporal
  printf "Codex sudo temporal desactivado.\n"
}

alias sudo-permisos='codex-sudo-on'

autoload -Uz compinit
compinit

if command -v mise >/dev/null 2>&1; then
  eval "$(mise activate zsh)"
  # Los shells de los agentes no dibujan el prompt, así que el hook de mise no corre: con los shims en el
  # PATH, `node` igual sale del mise.toml de la carpeta (p. ej. el Node que fija el CI del repo).
  export PATH="$HOME/.local/share/mise/shims:$PATH"
fi

if command -v zoxide >/dev/null 2>&1; then
  eval "$(zoxide init zsh)"
  alias cd='zd'
  zd() {
    if (( $# == 0 )); then
      builtin cd ~ || return
    elif [[ -d $1 ]]; then
      builtin cd "$1" || return
    else
      if ! z "$@"; then
        echo "Error: Directory not found"
        return 1
      fi

      printf "\U000F17A9 "
      pwd
    fi
  }
fi

if [[ -o zle && -t 0 && -t 1 ]] && command -v fzf >/dev/null 2>&1; then
  [[ -f /usr/share/fzf/completion.zsh ]] && source /usr/share/fzf/completion.zsh
  [[ -f /usr/share/fzf/key-bindings.zsh ]] && source /usr/share/fzf/key-bindings.zsh
fi

ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=8'

if [[ -f /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ]]; then
  source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
fi

if [[ ${TERM:-} != "dumb" ]] && command -v starship >/dev/null 2>&1; then
  eval "$(starship init zsh)"
fi

# Prompt pinned to the bottom, output scrolling above (Ghostty only; `bottom-prompt off` to disable).
# Until the first command, a resize repaints pokefetch for the new size instead of letting its art reflow.
command -v pokefetch >/dev/null 2>&1 && BOTTOM_PROMPT_HEADER_CMD='pokefetch --replay'
[[ -f "${XDG_CONFIG_HOME:-$HOME/.config}/zsh/bottom-prompt.zsh" ]] && source "${XDG_CONFIG_HOME:-$HOME/.config}/zsh/bottom-prompt.zsh"

_omarchy_zsh_complete() {
  local omarchy_path bin_dir prefix part
  omarchy_path=$(command -v omarchy 2>/dev/null) || return 1
  bin_dir=$(dirname -- "$(readlink -f -- "$omarchy_path" 2>/dev/null || printf '%s' "$omarchy_path")")
  [[ -d $bin_dir ]] || return 1

  prefix="omarchy"
  for part in ${words[2,-1]}; do
    [[ -z $part || $part == -* ]] && continue
    prefix+="-$part"
  done

  local -a candidates
  local file rest next
  for file in "$bin_dir/$prefix"-*(N); do
    [[ -f $file && -x $file ]] || continue
    rest="${file:t#$prefix-}"
    next="${rest%%-*}"
    [[ -n $next ]] && candidates+=("$next")
  done

  (( CURRENT == 2 )) && candidates+=("commands")
  _describe 'omarchy command' candidates
}

compdef _omarchy_zsh_complete omarchy

typeset -ga ZSH_HIGHLIGHT_HIGHLIGHTERS
typeset -gA ZSH_HIGHLIGHT_STYLES
ZSH_HIGHLIGHT_HIGHLIGHTERS=(main brackets pattern)
ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=9,bold'
ZSH_HIGHLIGHT_STYLES[reserved-word]='fg=13,bold'
ZSH_HIGHLIGHT_STYLES[alias]='fg=10,bold'
ZSH_HIGHLIGHT_STYLES[suffix-alias]='fg=10,bold'
ZSH_HIGHLIGHT_STYLES[global-alias]='fg=10,bold'
ZSH_HIGHLIGHT_STYLES[builtin]='fg=14,bold'
ZSH_HIGHLIGHT_STYLES[function]='fg=10,bold'
ZSH_HIGHLIGHT_STYLES[command]='fg=10,bold'
ZSH_HIGHLIGHT_STYLES[precommand]='fg=14,bold'
ZSH_HIGHLIGHT_STYLES[hashed-command]='fg=10,bold'
ZSH_HIGHLIGHT_STYLES[path]='fg=12,underline'
ZSH_HIGHLIGHT_STYLES[path_pathseparator]='fg=12'
ZSH_HIGHLIGHT_STYLES[globbing]='fg=11,bold'
ZSH_HIGHLIGHT_STYLES[history-expansion]='fg=11,bold'
ZSH_HIGHLIGHT_STYLES[single-hyphen-option]='fg=11'
ZSH_HIGHLIGHT_STYLES[double-hyphen-option]='fg=11'
ZSH_HIGHLIGHT_STYLES[back-quoted-argument]='fg=13'

# zsh-syntax-highlighting must be sourced last so it can wrap ZLE correctly.
if [[ -f /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]]; then
  source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
fi
