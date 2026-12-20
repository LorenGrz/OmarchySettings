# bottom-prompt.zsh - keep the zsh prompt pinned to the bottom of the terminal, command output
# scrolling above it (like Claude Code's input box).
#
# How: the last BOTTOM_PROMPT_LINES rows are reserved for the prompt. While the prompt is up, a scroll
# region (DECSTBM) covers the rows above; on Enter the command line is echoed into that region and
# output flows there. Programs that draw on the main screen (claude, codex, ...) run without the
# region, and the prompt scrolls them up before coming back.
#
# Enable: sourced from ~/.zshrc. Only active in Ghostty or foot (outside tmux) unless BOTTOM_PROMPT_FORCE=1:
# the resize cleanup relies on the terminal moving the saved cursor (DECSC) with the text when it reflows,
# which Ghostty does and tmux does not (under tmux, growing the window can wipe recent output).
# foot sets no TERM_PROGRAM, so it is recognized by the shell's parent process.
# Turn off for a session: `bottom-prompt off` (on: `bottom-prompt on`) or BOTTOM_PROMPT=0.
# Tunables: BOTTOM_PROMPT_RULE=0 (no separator line), BOTTOM_PROMPT_RULE_PCT (its width as % of the
#           terminal, default 100), BOTTOM_PROMPT_RULE_CHAR, BOTTOM_PROMPT_LINES (default 4: blank line + prompt + 2 spare for completion menus),
#           BOTTOM_PROMPT_SKIP (extra command names that must run on the full screen).

[[ -o interactive && -t 1 && ${TERM:-dumb} != dumb ]] || return 0
[[ ${BOTTOM_PROMPT:-1} == 1 ]] || return 0
if [[ ${BOTTOM_PROMPT_FORCE:-0} != 1 ]]; then
  [[ -z ${TMUX:-} ]] || return 0
  [[ ${TERM_PROGRAM:-} == ghostty || $(</proc/$PPID/comm) == foot ]] 2>/dev/null || return 0
fi

typeset -gi _bp_lines=${BOTTOM_PROMPT_LINES:-4}
# Rows the prompt itself spans (blank line + one line with starship's add_newline); zle redraws from the last.
typeset -gi _bp_prompt_rows=${BOTTOM_PROMPT_PROMPT_ROWS:-2}
typeset -gi _bp_active=0 _bp_fullscreen=0
# 0 until the first command runs (or Ctrl-L): until then the screen only holds the startup header, which
# TRAPWINCH repaints with BOTTOM_PROMPT_HEADER_CMD (e.g. `pokefetch --replay`) instead of letting it reflow.
typeset -gi _bp_ran=0
typeset -ga _bp_skip=(claude codex gemini agy vim nvim vi nano less man htop btop top ssh mosh tmux lazygit
  fzf yazi watch tig ncdu node python python3 ipython psql mysql sqlite3 ${=BOTTOM_PROMPT_SKIP:-})

# Rows of the scroll region (everything above the reserved area); 0 if the window is too small.
_bp_region() {
  local r=$(( LINES - _bp_lines ))
  (( r >= 3 )) && print -r -- $r || print -r -- 0
}

# Dim horizontal rule as the first line of the prompt: visual separator between history/output and
# the input. It lives inside PROMPT (wrapped at the end of this file) because zle repaints that row.
# BOTTOM_PROMPT_RULE=0 disables it; BOTTOM_PROMPT_RULE_CHAR changes the character.
# The width is a percentage of the terminal (BOTTOM_PROMPT_RULE_PCT, default 100 = full width). Lower it
# (e.g. BOTTOM_PROMPT_RULE_PCT=90) if a full-width line reflows into several rows when a tiled window
# gets narrower.
typeset -g _bp_rule_str=''
_bp_rule_update() {
  if [[ ${BOTTOM_PROMPT_RULE:-1} == 1 ]]; then
    local ch=${BOTTOM_PROMPT_RULE_CHAR:-─} pct=${BOTTOM_PROMPT_RULE_PCT:-100} w left pad
    (( pct < 10 )) && pct=10
    (( pct > 100 )) && pct=100
    w=$(( COLUMNS * pct / 100 ))
    (( w > COLUMNS )) && w=$COLUMNS
    (( w < 1 )) && w=1
    left=$(( (COLUMNS - w) / 2 ))
    pad=${(l:$w:: :)}                  # w spaces, then swapped for the rule character
    _bp_rule_str=${(l:$left:: :)}$'\e[2m'${pad// /$ch}$'\e[0m'
  else
    _bp_rule_str=''
  fi
}

# Read the real window size from the tty: LINES/COLUMNS can lag behind a resize (tiled windows are
# resized several times while the shell starts).
_bp_size() {
  local -a s; s=( $(command stty size 2>/dev/null </dev/tty) )
  (( ${#s} == 2 && s[1] > 0 && s[2] > 0 )) && { LINES=$s[1]; COLUMNS=$s[2] }
  return 0
}

# Row the cursor is on, asked to the terminal (DSR); empty if it does not answer within a second.
_bp_cursor_row() {
  local a row
  print -n '\e[6n' >/dev/tty
  IFS=';' read -rs -d R -t 1 a 2>/dev/null </dev/tty
  row=${${a##*\[}%%;*}   # reply is ESC [ row ; col
  [[ $row == <-> ]] && print -r -- $row
}

# precmd: re-establish the region and put the cursor on the first reserved row.
_bp_precmd() {
  _bp_size
  local r; r=$(_bp_region)
  if (( r == 0 )); then print -n '\e[r'; _bp_active=0; return; fi
  # Mark where the last output ended (DECSC): the next command's output continues from there, so the
  # window fills from the top (right under the pokefetch header) instead of from the bottom.
  print -n '\e7'
  if (( _bp_fullscreen )); then
    # A main-screen program may have drawn into the reserved rows. Ask where the cursor is (DSR) and
    # scroll only as much as needed to get its output back above them; the mark moves with it.
    local row; row=$(_bp_cursor_row)
    if [[ -n $row ]]; then
      if (( row > r )); then
        print -n "\e[${LINES};1H"; repeat $(( row - r )) print -n '\n'
        print -n "\e[${r};1H\e7"
      fi
    else
      # No answer from the terminal: assume it reached the bottom.
      print -n "\e[${LINES};1H"; repeat $_bp_lines print -n '\n'
      print -n "\e8\e[${_bp_lines}A\e7"
    fi
    _bp_fullscreen=0
  fi
  if (( _bp_wantclear )); then print -n '\e[2J\e[1;1H\e7'; _bp_wantclear=0; _bp_ran=1; fi
  _bp_active=1
  print -n "\e[1;${r}r\e[$(( r + 1 ));1H\e[J"
  _bp_rule_update
}

# preexec: the user pressed Enter. Move the typed command into the region and let output flow there.
_bp_preexec() {
  _bp_ran=1
  local r; r=$(_bp_region)
  (( r == 0 )) && return
  local first=${${(z)1}[1]}
  # Echo the command into the output area (dim), then free the reserved rows for its output.
  print -n '\e8\r\n'
  print -rn -- $'\e[2m❯ '"$1"$'\e[0m\n'
  print -n "\e7\e[$(( r + 1 ));1H\e[J\e8"
  if (( ${_bp_skip[(Ie)${first:t}]} )); then
    # Main-screen programs get the whole window; precmd scrolls them out of the reserved rows.
    # (DECSTBM homes the cursor, so save and restore it around the reset.)
    print -n '\e7\e[r\e8'; _bp_fullscreen=1; _bp_active=0
  fi
}

# Ctrl-L: stash what is typed, accept an empty line and let precmd clear the window and redraw
# the prompt in the reserved rows (zle's own redraw assumes a layout this script moves around).
typeset -gi _bp_wantclear=0
_bp_clear() {
  local r; r=$(_bp_region)
  (( r == 0 )) && { zle .clear-screen; return; }
  _bp_wantclear=1
  zle push-line
  zle accept-line
}
zle -N clear-screen _bp_clear

# Window resized: recompute the region and redraw.
TRAPWINCH() {
  (( _bp_active )) || return 0
  _bp_size
  local r; r=$(_bp_region)
  if (( r == 0 )); then print -n '\e[r'; return 0; fi
  # Like Claude Code, own what we draw instead of trusting the reflow: everything after the content mark
  # (DECSC, saved in precmd right after the last output) belongs to this script - blank gap, old rule,
  # old prompt and whatever zle already redrew on its own. The terminal moves that mark with the text when
  # it reflows, so restoring it and erasing to the end wipes exactly our rows at any old/new size.
  if (( ! _bp_ran )) && [[ -n ${BOTTOM_PROMPT_HEADER_CMD:-} ]]; then
    # Nothing but the startup header (pokefetch) on screen yet: we own it too, so repaint it for the new
    # size instead of keeping the terminal's reflow of it (side-by-side art + text breaks when rows re-wrap).
    # Scrollback only holds earlier copies of the header at this point, so it is cleared as well.
    print -n '\e[r\e[H\e[2J\e[3J'
    eval "$BOTTOM_PROMPT_HEADER_CMD"
  else
    print -n '\e8\e[J'
  fi
  # Terminals that do not move the mark on reflow (tmux, for one) can leave it inside the new reserved
  # rows; output would then be written there and wiped. Pull it up to the last row of the output area.
  local mrow; mrow=$(_bp_cursor_row)
  [[ -n $mrow ]] && (( mrow > r )) && print -n "\e[${r};1H"
  print -n '\e7'
  setopt localoptions extendedglob
  local pw=0 exp last
  if (( CURSOR > 0 )); then
    # Typed text may wrap: zle redraws from the row it believes the prompt starts on, which depends on
    # the prompt line's width.
    exp=$(print -rP -- "${_bp_prompt_orig:-$PROMPT}" 2>/dev/null)
    last=${exp##*$'\n'}
    last=${last//$'\e'\[[0-9;]#m/}
    last=${last//$'\e'\]*$'\a'/}
    pw=${#last}
  fi
  # Then lay out the reserved rows for the new size. zle's reset-prompt moves up from the cursor to the
  # prompt's first row by the number of rows it believes sit above the cursor (rule row + wrapped text),
  # so park the cursor that many rows below the rule's row and it lands exactly on it.
  print -n "\e[1;${r}r\e[$(( r + 1 ));1H\e[J"
  _bp_rule_update
  local below=$(( _bp_prompt_rows - 1 + (pw + CURSOR) / COLUMNS ))
  (( r + 1 + below > LINES )) && below=$(( LINES - r - 1 ))
  print -n "\e[$(( r + 1 + below ));1H"
  zle && zle reset-prompt
  return 0
}

_bp_exit() { print -n '\e[r' }

# Put the rule in front of the prompt. If the prompt does not already start with a newline (starship's
# add_newline does), add one so the rule sits on its own row; the prompt keeps spanning 2 rows.
typeset -g _bp_prompt_orig=''
_bp_wrap_prompt() {
  [[ -n $_bp_prompt_orig ]] && return 0
  setopt prompt_subst
  _bp_prompt_orig=$PROMPT
  local sep='' expanded
  expanded=$(print -rP -- "$PROMPT" 2>/dev/null)
  [[ $expanded == $'\n'* ]] || sep=$'\n'
  PROMPT='%{${_bp_rule_str}%}'$sep$PROMPT
}
_bp_unwrap_prompt() {
  [[ -n $_bp_prompt_orig ]] || return 0
  PROMPT=$_bp_prompt_orig; _bp_prompt_orig=''
}

bottom-prompt() {
  case ${1:-} in
    off)
      add-zsh-hook -d precmd _bp_precmd; add-zsh-hook -d preexec _bp_preexec
      _bp_unwrap_prompt
      print -n '\e[r'; _bp_active=0; zle -A .clear-screen clear-screen ;;
    on)
      add-zsh-hook precmd _bp_precmd; add-zsh-hook preexec _bp_preexec
      _bp_wrap_prompt
      zle -N clear-screen _bp_clear ;;
    *) print -r -- "usage: bottom-prompt on|off" >&2; return 1 ;;
  esac
}

autoload -Uz add-zsh-hook
_bp_rule_update
_bp_wrap_prompt
add-zsh-hook precmd _bp_precmd
add-zsh-hook preexec _bp_preexec
add-zsh-hook zshexit _bp_exit
