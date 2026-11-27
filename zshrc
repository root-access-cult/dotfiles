# ZSHRC UNIFICATO v11 — interattivo e colorato · l'env arriva da .zshenv
# Compatibile: macOS + Linux · degradazione pulita sul probe

# ── Opzioni shell ────────────────────────────────────────────────────
setopt AUTO_CD AUTO_PUSHD PUSHD_IGNORE_DUPS PUSHD_SILENT
setopt EXTENDED_GLOB NO_CASE_GLOB INTERACTIVE_COMMENTS PROMPT_SUBST
# CORRECT rimosso: troppo invadente; tienilo qui se lo vuoi
zmodload zsh/datetime   # fornisce $EPOCHSECONDS per il timer

# ── History ──────────────────────────────────────────────────────────
HISTFILE="${HISTFILE:-$HOME/.zsh_history}"
HISTSIZE=50000; SAVEHIST=50000
setopt APPEND_HISTORY INC_APPEND_HISTORY SHARE_HISTORY
setopt HIST_IGNORE_DUPS HIST_IGNORE_ALL_DUPS HIST_IGNORE_SPACE
setopt HIST_REDUCE_BLANKS HIST_FIND_NO_DUPS

# ── Colori ───────────────────────────────────────────────────────────
autoload -Uz colors && colors
command -v dircolors >/dev/null 2>&1 && eval "$(dircolors -b)"

# ── Completamento (menu, colori, descrizioni) ────────────────────────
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

# ── Plugin (caricati solo se presenti) ───────────────────────────────
for plugin in zsh-autosuggestions zsh-syntax-highlighting; do
  for _pf in "/usr/share/${plugin}/${plugin}.zsh" \
             "/usr/share/zsh/plugins/${plugin}/${plugin}.zsh" \
             "/opt/homebrew/share/${plugin}/${plugin}.zsh" \
             "/usr/local/share/${plugin}/${plugin}.zsh"; do
    if [[ -r "$_pf" ]]; then source "$_pf"; break; fi
  done
done
unset plugin _pf

# ── Alias ────────────────────────────────────────────────────────────
alias ..='cd ..' ...='cd ../..' ....='cd ../../..' d='dirs -v'
if [[ "$OSTYPE" == darwin* ]]; then
  alias ls='ls -G' la='ls -AG' ll='ls -lahG'
  alias df='df -h' free='vm_stat' ports='lsof -i -P -n'
else
  alias ls='ls --color=auto --group-directories-first'
  alias la='ls -A --color=auto' ll='ls -lah --color=auto'
  alias df='df -hT' free='free -h' ports='ss -tulnp'
  (( $+commands[ip] )) && alias ipy='ip -color=auto'
fi
alias cp='cp -iv' mv='mv -iv' rm='rm -Iv' mkdir='mkdir -pv'
alias grep='grep --color=auto' egrep='egrep --color=auto'
alias cls='clear' reload='exec zsh -l'
alias h='history -i | tail -30' hg='history -i | grep -i'
alias now='date +"%T"' epoch='date +%s'

if (( $+commands[apt] )); then
  alias apt-update='sudo apt update'
  alias apt-upgrade='sudo apt update && sudo apt upgrade -y'
  alias apt-clean='sudo apt autoremove --purge -y'
elif (( $+commands[brew] )); then
  alias brew-update='brew update && brew upgrade'
  alias brew-clean='brew cleanup'
fi
[[ -f "$HOME/cluster-off.sh" ]]    && alias cluster-off="$HOME/cluster-off.sh"
[[ -f "$HOME/cluster-backup.sh" ]] && alias cluster-backup="$HOME/cluster-backup.sh"

# ── Man pages a colori ───────────────────────────────────────────────
export LESS='-R'
export LESS_TERMCAP_mb=$'\e[1;31m'  LESS_TERMCAP_md=$'\e[1;36m'
export LESS_TERMCAP_me=$'\e[0m'     LESS_TERMCAP_so=$'\e[1;44;33m'
export LESS_TERMCAP_se=$'\e[0m'     LESS_TERMCAP_us=$'\e[1;32m'
export LESS_TERMCAP_ue=$'\e[0m'

# ── Tema per ruolo ───────────────────────────────────────────────────
case "$NODE_ROLE" in
  controller) HOST_COLOR="cyan";    ROLE_ICON="🎛" ;;
  compute)    HOST_COLOR="magenta"; ROLE_ICON="🖥" ;;
  probe)      HOST_COLOR="green";   ROLE_ICON="📡" ;;
  lab)        HOST_COLOR="blue";    ROLE_ICON="🔬" ;;
  *)          HOST_COLOR="white";   ROLE_ICON="💻" ;;
esac

# ── Git: branch + dirty + ahead/behind ───────────────────────────────
function _git_info() {
  local ref
  ref=$(git symbolic-ref --short HEAD 2>/dev/null) || \
  ref=$(git rev-parse --short HEAD 2>/dev/null) || return
  local dirty="" ab=""
  git diff --quiet --ignore-submodules HEAD 2>/dev/null || dirty=" %F{yellow}⚡%f"
  local up=$(git rev-parse --abbrev-ref @{upstream} 2>/dev/null)
  if [[ -n "$up" ]]; then
    local ahead=$(git rev-list --count "$up"..HEAD 2>/dev/null)
    local behind=$(git rev-list --count HEAD.."$up" 2>/dev/null)
    [[ "${ahead:-0}"  -gt 0 ]] && ab+=" %F{cyan}↑${ahead}%f"
    [[ "${behind:-0}" -gt 0 ]] && ab+=" %F{magenta}↓${behind}%f"
  fi
  echo " %F{blue}⎇ ${ref}%f${dirty}${ab}"
}

# ── Stato d'uscita ───────────────────────────────────────────────────
function _exit_status() {
  [[ $? -ne 0 ]] && echo " %F{red}✖ $?%f"
}

# ── Timer: tempo di esecuzione comandi lunghi ────────────────────────
typeset -g _cmd_start=0 _cmd_dur=""
function _start_timer() { _cmd_start=$EPOCHSECONDS; }
function _stop_timer() {
  _cmd_dur=""
  if [[ $_cmd_start -gt 0 ]]; then
    local d=$(( EPOCHSECONDS - _cmd_start ))
    (( d >= 3 )) && _cmd_dur=" %F{blue}⏱ ${d}s%f"
    _cmd_start=0
  fi
}

# ── Prompt: ricco ovunque, minimo sul probe ──────────────────────────
if [[ "$NODE_ROLE" == probe ]]; then
  PROMPT='%F{green}%n@%m%f:%~ %# '
else
  function _build_prompt() {
    local nl=$'\n'
    PROMPT="%F{cyan}╭─[%F{white}%*%F{cyan}]─[%F{green}%n%F{white}@%F{${HOST_COLOR}}%m%F{cyan}]%F{yellow} %~%f\$(_git_info)\$(_exit_status)${nl}%F{cyan}╰─%F{${HOST_COLOR}}❯%f "
    RPROMPT="${_cmd_dur}"
  }
  autoload -Uz add-zsh-hook
  add-zsh-hook preexec _start_timer
  add-zsh-hook precmd  _stop_timer
  add-zsh-hook precmd  _build_prompt
fi

# ── Keybindings ──────────────────────────────────────────────────────
bindkey -e
bindkey '^[[A' history-beginning-search-backward
bindkey '^[[B' history-beginning-search-forward
bindkey '^R'   history-incremental-search-backward
bindkey '^[OH' beginning-of-line
bindkey '^[OF' end-of-line

# ── Local overrides ──────────────────────────────────────────────────
[[ -f "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"
:
