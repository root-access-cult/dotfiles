#!/bin/sh
set -eu
REPO=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
STAMP=$(date +%Y%m%d-%H%M%S)
link() {
  src="$REPO/$1"; dst="$HOME/$2"
  [ -e "$src" ] || { printf 'skip   %s\n' "$1"; return 0; }
  if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then printf 'ok     %s\n' "$2"; return 0; fi
  if [ -e "$dst" ] || [ -L "$dst" ]; then mv "$dst" "$dst.pre-dotfiles-$STAMP"; printf 'backup %s\n' "$2"; fi
  ln -s "$src" "$dst"; printf 'link   %s\n' "$2"
}
link env.posix .env.posix; link env.nodes .env.nodes; link env.d .env.d
link zshrc .zshrc; link zshenv .zshenv; link zprofile .zprofile; link profile .profile
link gaming.env.compat .gaming.env
if [ ! -f "$HOME/.env.local" ]; then
  printf 'NODE_ROLE=workstation\nENV_MODULES="cluster"\nCLUSTER_SELF=\n' > "$HOME/.env.local"
  printf 'creato ~/.env.local minimale (esegui ./setup-node.sh)\n'
fi
printf '\nFatto. Nuova shell: exec zsh -l\n'
mkdir -p "$HOME/.ssh"; chmod 700 "$HOME/.ssh"
link ssh/config .ssh/config
[ -f "$HOME/.ssh/config.local" ] || { : > "$HOME/.ssh/config.local"; chmod 600 "$HOME/.ssh/config.local"; }
