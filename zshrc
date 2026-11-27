# ═══════════════════════════════════════════════════════════════════
# ZSHRC UNIFICATO v13 — interattivo, colorato, role-aware
# Compatibile: macOS + Linux · degradazione pulita sul probe (PiZero)
# L'env arriva da .zshenv → .env.posix
# ═══════════════════════════════════════════════════════════════════

# ── 1. Opzioni shell ────────────────────────────────────────────────
setopt AUTO_CD              # digiti il nome della dir → cd
setopt AUTO_PUSHD           # ogni cd pusha nello stack
setopt PUSHD_IGNORE_DUPS
setopt PUSHD_SILENT
setopt EXTENDED_GLOB
setopt NO_CASE_GLOB
setopt INTERACTIVE_COMMENTS
setopt PROMPT_SUBST
setopt NO_BEEP              # niente beep fastidiosi

zmodload zsh/datetime       # fornisce $EPOCHSECONDS

# ── 2. History ──────────────────────────────────────────────────────
HISTFILE="${HISTFILE:-$HOME/.zsh_history}"
HISTSIZE=100000
SAVEHIST=100000
setopt APPEND_HISTORY INC_APPEND_HISTORY SHARE_HISTORY
setopt HIST_IGNORE_DUPS HIST_IGNORE_ALL_DUPS HIST_IGNORE_SPACE
setopt HIST_REDUCE_BLANKS HIST_FIND_NO_DUPS HIST_VERIFY EXTENDED_HISTORY

# ── 3. Colori e tema ────────────────────────────────────────────────
autoload -Uz colors && colors
command -v dircolors >/dev/null 2>&1 && eval "$(dircolors -b)"

# Tema per ruolo
case "$NODE_ROLE" in
  controller) HOST_COLOR="cyan";    ROLE_GLYPH="◆" ;;
  compute)    HOST_COLOR="magenta"; ROLE_GLYPH="⚙" ;;
  probe)      HOST_COLOR="green";   ROLE_GLYPH="◉" ;;
  lab)        HOST_COLOR="blue";    ROLE_GLYPH="⚗" ;;
  *)          HOST_COLOR="white";   ROLE_GLYPH="●" ;;
esac

# Palette stati
typeset -g C_OK="green" C_WARN="yellow" C_ERR="red" C_INFO="cyan"
typeset -g C_GIT="blue" C_GIT_DIRTY="yellow" C_GIT_STAGED="green"
typeset -g C_DIM="grey"

# ── 4. Plugin (se presenti) ─────────────────────────────────────────
for plugin in zsh-autosuggestions zsh-syntax-highlighting; do
  for _pf in "/usr/share/${plugin}/${plugin}.zsh" \
             "/usr/share/zsh/plugins/${plugin}/${plugin}.zsh" \
             "/opt/homebrew/share/${plugin}/${plugin}.zsh" \
             "/usr/local/share/${plugin}/${plugin}.zsh"; do
    if [[ -r "$_pf" ]]; then source "$_pf"; break; fi
  done
done
unset plugin _pf

# ── 5. Completamento ────────────────────────────────────────────────
autoload -Uz compinit && compinit -u
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' menu select
zstyle ':completion:*' group-name ''
zstyle ':completion:*' use-cache yes
zstyle ':completion:*' cache-path "$HOME/.cache/zsh-completion"
zstyle ':completion:*:descriptions' format '%F{yellow}── %d ──%f'
zstyle ':completion:*:warnings'      format '%F{red}✗ nessuna corrispondenza%f'
zstyle ':completion:*:*:kill:*:processes' list-colors '=(#b) #([0-9]#)*=01;34'
zstyle ':completion:*:*:*:*:default' menu yes select search

# ── 6. Git info (avanzato) ──────────────────────────────────────────
function _git_info() {
  local ref
  ref=$(git symbolic-ref --short HEAD 2>/dev/null) || \
  ref=$(git rev-parse --short HEAD 2>/dev/null) || return

  local seg=" %F{${C_GIT}}⎇ ${ref}%f"

  # Staged changes
  if ! git diff --cached --quiet --ignore-submodules 2>/dev/null; then
    seg+=" %F{${C_GIT_STAGED}}✓%f"
  fi
  # Unstaged changes
  if ! git diff --quiet --ignore-submodules HEAD 2>/dev/null; then
    seg+=" %F{${C_GIT_DIRTY}}✗%f"
  fi
  # Untracked
  if [[ -n $(git ls-files --others --exclude-standard 2>/dev/null) ]]; then
    seg+=" %F{${C_DIM}}◌%f"
  fi
  # Ahead/behind upstream
  local up=$(git rev-parse --abbrev-ref @{upstream} 2>/dev/null)
  if [[ -n "$up" ]]; then
    local ahead=$(git rev-list --count "$up"..HEAD 2>/dev/null)
    local behind=$(git rev-list --count HEAD.."$up" 2>/dev/null)
    [[ "${ahead:-0}"  -gt 0 ]] && seg+=" %F{${C_INFO}}↑${ahead}%f"
    [[ "${behind:-0}" -gt 0 ]] && seg+=" %F{${C_ERR}}↓${behind}%f"
  fi

  echo "$seg"
}

# ── 7. System info ──────────────────────────────────────────────────
function _sys_load() {
  if [[ -r /proc/loadavg ]]; then
    cut -d' ' -f1 /proc/loadavg
  else
    sysctl -n vm.loadavg 2>/dev/null | tr -d '{}' | awk '{print $1}'
  fi
}

function _cpu_temp() {
  # Solo su compute Linux con thermal zone
  if [[ "$NODE_ROLE" == "compute" && -r /sys/class/thermal/thermal_zone0/temp ]]; then
    local t=$(( $(cat /sys/class/thermal/thermal_zone0/temp) / 1000 ))
    local col="yellow"; (( t > 75 )) && col="red"
    printf ' %F{%s}🌡%d°%f' "$col" "$t"
  fi
}

function _battery() {
  [[ "$OSTYPE" == darwin* ]] || return
  local b
  b=$(pmset -g batt 2>/dev/null | awk -F'; ' '/InternalBattery/ {print $2, $3}' | head -1)
  [[ -z "$b" ]] && return
  local pct=${b%% *}
  local src=${b#* }
  local col="green"
  (( ${pct%\%} < 50 )) && col="yellow"
  (( ${pct%\%} < 25 )) && col="red"
  case "$src" in
    *charging*|*AC*) printf ' %F{yellow}⚡%s%%%f' "$pct" ;;
    *)               printf ' %F{%s}▐%s%%%f' "$col" "$pct" ;;
  esac
}

function _venv_info() {
  if [[ -n "$VIRTUAL_ENV" ]]; then
    printf ' %F{cyan}⬡ %s%f' "${VIRTUAL_ENV:t}"
  fi
}

# ── 8. Timer e durata comandi ───────────────────────────────────────
typeset -g _cmd_start=0 _last_duration=""

function _format_duration() {
  local s=$1
  if (( s < 60 )); then echo "${s}s"
  elif (( s < 3600 )); then echo "$((s/60))m $((s%60))s"
  else echo "$((s/3600))h $(((s%3600)/60))m"; fi
}

function _start_timer() { _cmd_start=$EPOCHSECONDS; }
function _stop_timer() {
  _last_duration=""
  if [[ $_cmd_start -gt 0 ]]; then
    local d=$(( EPOCHSECONDS - _cmd_start ))
    if (( d >= 3 )); then
      local col="blue"
      (( d >= 30 ))  && col="yellow"
      (( d >= 120 )) && col="red"
      _last_duration=" %F{${col}}⏱ $(_format_duration $d)%f"
    fi
    _cmd_start=0
  fi
}

# ── 9. Exit status ──────────────────────────────────────────────────
function _exit_status() {
  [[ $? -ne 0 ]] && echo " %F{${C_ERR}}✖ $?%f"
}

# ── 10. Command not found handler ───────────────────────────────────
command_not_found_handler() {
  print -P "%F{red}✗ comando non trovato:%f $1"
  local -a matches
  matches=(${(f)"$(print -l ${(k)commands} | grep -i "^$1" | head -3)"})
  if (( ${#matches[@]} > 0 )); then
    print -P "%F{yellow}  forse: %f${matches[*]}"
  fi
  return 127
}

# ── 11. Prompt builder (role-aware) ─────────────────────────────────
function _build_prompt() {
  local nl=$'\n'

  # ── Prompt minimo per probe ──
  if [[ "$NODE_ROLE" == probe ]]; then
    PROMPT='%F{green}◉ %n@%m%f:%~ %# '
    RPROMPT=""
    return
  fi

  # Segmenti linea 1
  local seg_time="%F{${C_DIM}}%*%f"
  local seg_user="%F{green}%n%f%F{${C_DIM}}@%f%F{${HOST_COLOR}}%m%f"
  local seg_role="%F{${HOST_COLOR}}${ROLE_GLYPH}%f"
  local seg_path="%F{yellow}%~%f"

  # Indicatori di stato
  local ssh_ind=""
  [[ -n "$SSH_CONNECTION" ]] && ssh_ind=" %F{${C_WARN}}⚿ ssh%f"

  local jobs_ind=""
  local jcount=$(jobs -l 2>/dev/null | wc -l)
  [[ $jcount -gt 0 ]] && jobs_ind=" %F{${C_INFO}}⚙ ${jcount}%f"

  # Costruisci
  PROMPT="%F{cyan}╭─[${seg_time}]─[${seg_user} ${seg_role}]─${seg_path}\$(_git_info)\$(_venv_info)\$(_exit_status)${ssh_ind}${jobs_ind}${nl}%F{cyan}╰─%F{${HOST_COLOR}}❯%f "

  # RPROMPT: system info + timer
  local rinfo=""
  local load=$(_sys_load)
  rinfo+="%F{${C_DIM}}λ %F{${C_INFO}}${load}%f"
  rinfo+=$(_cpu_temp)
  rinfo+=$(_battery)
  rinfo+="${_last_duration}"
  RPROMPT="$rinfo"
}

# ── 12. Hooks ───────────────────────────────────────────────────────
autoload -Uz add-zsh-hook
add-zsh-hook preexec _start_timer
add-zsh-hook precmd  _stop_timer
add-zsh-hook precmd  _build_prompt

# ── 13. Alias ───────────────────────────────────────────────────────
# Navigazione
alias ..='cd ..' ...='cd ../..' ....='cd ../../..' .....='cd ../../../..'
alias d='dirs -v'
alias 1='cd -' 2='cd -2' 3='cd -3' 4='cd -4' 5='cd -5'

# Listing (per-OS)
if [[ "$OSTYPE" == darwin* ]]; then
  alias ls='ls -G' la='ls -AG' ll='ls -lahG' lt='ls -latG'
  alias df='df -h' free='vm_stat' ports='lsof -i -P -n'
else
  alias ls='ls --color=auto --group-directories-first'
  alias la='ls -A --color=auto' ll='ls -lah --color=auto' lt='ls -lat --color=auto'
  alias df='df -hT' free='free -h' ports='ss -tulnp'
  (( $+commands[ip] )) && alias ipy='ip -color=auto'
fi

# Protezione file
alias cp='cp -iv' mv='mv -iv' rm='rm -Iv' mkdir='mkdir -pv'
alias grep='grep --color=auto' egrep='egrep --color=auto'
alias cls='clear' reload='exec zsh -l'
alias h='history -i | tail -30' hg='history -i | grep -i'
alias now='date +"%T"' epoch='date +%s'

# Pacchetti
if (( $+commands[apt] )); then
  alias apt-update='sudo apt update'
  alias apt-upgrade='sudo apt update && sudo apt upgrade -y'
  alias apt-clean='sudo apt autoremove --purge -y'
elif (( $+commands[brew] )); then
  alias brew-update='brew update && brew upgrade'
  alias brew-clean='brew cleanup'
fi

# Cluster scripts (se esistono)
[[ -f "$HOME/cluster-off.sh" ]]    && alias cluster-off="$HOME/cluster-off.sh"
[[ -f "$HOME/cluster-backup.sh" ]] && alias cluster-backup="$HOME/cluster-backup.sh"

# ── 14. Man pages a colori ──────────────────────────────────────────
export LESS='-R'
export LESS_TERMCAP_mb=$'\e[1;31m'  LESS_TERMCAP_md=$'\e[1;36m'
export LESS_TERMCAP_me=$'\e[0m'     LESS_TERMCAP_so=$'\e[1;44;33m'
export LESS_TERMCAP_se=$'\e[0m'     LESS_TERMCAP_us=$'\e[1;32m'
export LESS_TERMCAP_ue=$'\e[0m'

# ── 15. Keybindings ─────────────────────────────────────────────────
bindkey -e
bindkey '^[[A' history-beginning-search-backward
bindkey '^[[B' history-beginning-search-forward
bindkey '^R'   history-incremental-search-backward
bindkey '^[OH' beginning-of-line
bindkey '^[OF' end-of-line
bindkey '^[[H' beginning-of-line
bindkey '^[[F' end-of-line
bindkey '^[[3~' delete-char

# ── 16. Overrides locali ────────────────────────────────────────────
[[ -f "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"
:
