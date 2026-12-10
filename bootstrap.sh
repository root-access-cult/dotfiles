#!/bin/sh
set -eu

REPO=$(CDPATH= cd "$(dirname "$0")" && pwd)
STAMP=$(date +%Y%m%d-%H%M%S)

link() {
  src=$REPO/$1
  dst=$HOME/$2
  if [ ! -f "$src" ] && [ ! -d "$src" ]; then
    printf 'skip   %s\n' "$1"
    return 0
  fi
  # POSIX sh has no portable readlink. Back up any pre-existing destination,
  # including symlinks, rather than guessing whether it points at this checkout.
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    mv "$dst" "$dst.pre-dotfiles-$STAMP"
    printf 'backup %s\n' "$2"
  fi
  ln -s "$src" "$dst"
  printf 'link   %s\n' "$2"
}

link env.posix .env.posix
link env.nodes .env.nodes
link env.d .env.d
link zshrc .zshrc
link zshenv .zshenv
link zprofile .zprofile
link profile .profile
link gaming.env.compat .gaming.env

# Bootstrap only installs links; deployment-specific settings are collected
# later by setup-node.sh, never guessed or written here.
if [ ! -f "$HOME/.env.local" ]; then
  (umask 077; printf '# Local settings are collected by setup-node.sh after bootstrap.\n' > "$HOME/.env.local")
  printf 'creato ~/.env.local vuoto; esegui ./setup-node.sh per configurare questa macchina\n'
fi

printf '\nBootstrap completato. Configura i valori locali con ./setup-node.sh.\n'
mkdir -p "$HOME/.ssh"
chmod 700 "$HOME/.ssh"
link ssh/config .ssh/config
[ -f "$HOME/.ssh/config.local" ] || { : > "$HOME/.ssh/config.local"; chmod 600 "$HOME/.ssh/config.local"; }
