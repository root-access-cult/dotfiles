command -v dircolors >/dev/null 2>&1 && eval "$(dircolors -b)"
# ZSHRC UNIFICATO v9 — solo interattivo; l'env arriva da .zshenv
setopt AUTO_CD AUTO_PUSHD PUSHD_IGNORE_DUPS PUSHD_SILENT
setopt EXTENDED_GLOB NO_CASE_GLOB CORRECT INTERACTIVE_COMMENTS PROMPT_SUBST
HISTFILE="${HISTFILE:-$HOME/.zsh_history}"; HISTSIZE=50000; SAVEHIST=50000
setopt APPEND_HISTORY INC_APPEND_HISTORY SHARE_HISTORY
setopt HIST_IGNORE_DUPS HIST_IGNORE_ALL_DUPS HIST_REDUCE_BLANKS HIST_IGNORE_SPACE
autoload -Uz compinit && compinit -u 2>/dev/null
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' menu select
zstyle ':completion:*:descriptions' format '%F{yellow}-- %d --%f'
zstyle ':completion:*:warnings' format '%F{red}Nessuna corrispondenza%f'
for plugin in zsh-autosuggestions zsh-syntax-highlighting; do
  for _pf in "/usr/share/${plugin}/${plugin}.zsh" \
             "/opt/homebrew/share/${plugin}/${plugin}.zsh" \
             "/usr/local/share/${plugin}/${plugin}.zsh"; do
    if [[ -r "$_pf" ]]; then source "$_pf"; break; fi
  done
done
alias ..='cd ..' ...='cd ../..' d='dirs -v'
if [[ "$OSTYPE" == darwin* ]]; then
  alias ll='ls -lahG' la='ls -AG' df='df -h' free='vm_stat' ports='lsof -i -P -n'
else
  alias ll='ls -lah --color=auto --group-directories-first' la='ls -A --color=auto'
  alias df='df -hT' free='free -h' ports='ss -tulnp'
fi
alias cp='cp -iv' mv='mv -iv' rm='rm -Iv' mkdir='mkdir -pv'
alias grep='grep --color=auto' cls='clear' reload='exec zsh -l'
if (( $+commands[apt] )); then
  alias apt-update='sudo apt update'
  alias apt-upgrade='sudo apt update && sudo apt upgrade -y'
  alias apt-clean='sudo apt autoremove --purge -y'
elif (( $+commands[brew] )); then
  alias brew-update='brew update && brew upgrade' brew-clean='brew cleanup'
fi
[[ -f "$HOME/cluster-off.sh" ]] && alias cluster-off="$HOME/cluster-off.sh"
[[ -f "$HOME/cluster-backup.sh" ]] && alias cluster-backup="$HOME/cluster-backup.sh"
case "$NODE_ROLE" in
  controller) HOST_COLOR="cyan";; compute) HOST_COLOR="magenta";;
  probe) HOST_COLOR="green";; lab) HOST_COLOR="blue";; *) HOST_COLOR="white";;
esac
function _git_info() {
  local ref
  ref=$(git symbolic-ref --short HEAD 2>/dev/null) || ref=$(git rev-parse --short HEAD 2>/dev/null) || return
  local dirty=""
  git diff --quiet --ignore-submodules 2>/dev/null || dirty=" %F{yellow}⚡%f"
  echo " %F{magenta}⎇ ${ref}%f$dirty"
}
function _update_prompt {
  local exit_status="%(?.. %F{red}✖ %?%f)"
  PROMPT="%F{cyan}╭─[%F{white}%*%F{cyan}]─[%F{green}%n%F{white}@%F{${HOST_COLOR}}%m%F{cyan}]─%F{yellow}%40<...<%~%f\$(_git_info)${exit_status}"$'\n'"%F{cyan}╰─❯%f "
}
autoload -Uz add-zsh-hook
add-zsh-hook precmd _update_prompt
bindkey -e
bindkey '^[[A' history-beginning-search-backward
bindkey '^[[B' history-beginning-search-forward
bindkey '^R' history-incremental-search-backward
[[ -f "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"
:
