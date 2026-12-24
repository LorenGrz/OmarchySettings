# If not running interactively, don't do anything (leave this at the top of this file)
[[ $- != *i* ]] && return

# All the default Omarchy aliases and functions
# (don't mess with these directly, just overwrite them here!)
# /etc/omarchy.conf is written by omarchy-dev-link. When absent, force the
# package default instead of preserving a stale inherited dev-link value before
# we decide which rc file to source.
if [[ -f /etc/omarchy.conf ]]; then
  source /etc/omarchy.conf
  export OMARCHY_PATH="${OMARCHY_PATH:-/usr/share/omarchy}"
else
  export OMARCHY_PATH=/usr/share/omarchy
fi
source "$OMARCHY_PATH/default/bash/rc"

[[ -t 1 ]] && command -v pokefetch >/dev/null 2>&1 && pokefetch

# Add your own exports, aliases, and functions here.
# SDK de Android (sin Android Studio): uno solo, en $HOME (el paquete android-sdk-cmdline-tools-latest crea otro en /opt).
if [[ -d "$HOME/Android/Sdk" ]]; then
  export ANDROID_HOME="$HOME/Android/Sdk" ANDROID_SDK_ROOT="$HOME/Android/Sdk"
  export PATH="$PATH:$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$ANDROID_HOME/cmdline-tools/latest/bin"
fi
#
# Make an alias for invoking commands you use constantly
# alias p='python'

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

alias ls='ls --color=auto'
alias ll='ls -lah --color=auto'
alias grep='grep --color=auto'
alias egrep='egrep --color=auto'
alias fgrep='fgrep --color=auto'
alias diff='diff --color=auto'
alias ip='ip --color=auto'

export ELECTRON_OZONE_PLATFORM_HINT=x11

[ -f "$HOME/.local/bin/env" ] && . "$HOME/.local/bin/env"
