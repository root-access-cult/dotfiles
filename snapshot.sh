#!/bin/sh
set -eu

REPO_DIR=$(CDPATH= cd "$(dirname "$0")" && pwd)
[ -f "$HOME/.env.posix" ] && . "$HOME/.env.posix"
[ -f "$REPO_DIR/env.nodes" ] && . "$REPO_DIR/env.nodes"
[ -f "$HOME/.env.local" ] && . "$HOME/.env.local"

MACPRO_HOST=${MACPRO_HOST:-}
PIZERO_HOST=${PIZERO_HOST:-}
PIZERO_IP=${PIZERO_IP:-}
PIZERO_SSH_USER=${PIZERO_SSH_USER:-}
ADGUARD_CONFIG=${ADGUARD_CONFIG:-}
SNAPSHOT_BASE=${DOTFILES_SNAPSHOT_DIR:-${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/snapshots}
OUT_DIR=${1:-$SNAPSHOT_BASE/$(date +%Y%m%d-%H%M%S)}

[ -n "$MACPRO_HOST" ] || { printf 'MACPRO_HOST non configurato; esegui setup-node.sh.\n' >&2; exit 1; }
[ -n "$PIZERO_IP" ] || { printf 'PIZERO_IP non configurato; esegui setup-node.sh.\n' >&2; exit 1; }
[ -n "$ADGUARD_CONFIG" ] || { printf 'ADGUARD_CONFIG non configurato; esegui setup-node.sh.\n' >&2; exit 1; }
mkdir -p "$OUT_DIR"

ssh "$MACPRO_HOST" 'sudo nft list ruleset' > "$OUT_DIR/macpro-nftables.conf"
ssh "$MACPRO_HOST" 'nmcli connection show' > "$OUT_DIR/macpro-nm-connections.txt"
ssh "$MACPRO_HOST" 'sysctl net.ipv4.ip_forward' > "$OUT_DIR/macpro-sysctl.txt"
if [ -n "$PIZERO_SSH_USER" ]; then
  _remote=$PIZERO_SSH_USER@$PIZERO_IP
else
  _remote=$PIZERO_IP
fi
ssh "$_remote" "grep -n -C 4 -E 'bootstrap_dns:|upstream_dns:|bind_hosts:' '$ADGUARD_CONFIG'" > "$OUT_DIR/adguard-excerpt.yaml"
printf 'Snapshot salvato in: %s\n' "$OUT_DIR"
