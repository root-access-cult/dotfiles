#!/bin/sh
set -eu

REPO_DIR="$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)"

[ -f "$REPO_DIR/env.nodes" ] && . "$REPO_DIR/env.nodes"
[ -f "$HOME/.env.nodes" ] && . "$HOME/.env.nodes"
[ -f "$HOME/.env.local" ] && . "$HOME/.env.local"

MACPRO_HOST="${MACPRO_HOST:-}"
PIZERO_HOST="${PIZERO_HOST:-}"
PIZERO_IP="${PIZERO_IP:-}"
PIZERO_SSH_USER="${PIZERO_SSH_USER:-${ENV_USER:-root}}"

SNAPSHOT_BASE="${DOTFILES_SNAPSHOT_DIR:-${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/snapshots}"
OUT_DIR="${1:-$SNAPSHOT_BASE/$(date +%Y%m%d-%H%M%S)}"
mkdir -p "$OUT_DIR"

[ -n "$MACPRO_HOST" ] || { printf 'MACPRO_HOST is not configured in ~/.env.local or ~/.env.nodes\n' >&2; exit 1; }
[ -n "$PIZERO_IP" ] || { printf 'PIZERO_IP is not configured in ~/.env.local or ~/.env.nodes\n' >&2; exit 1; }

ssh "$MACPRO_HOST" 'sudo nft list ruleset' > "$OUT_DIR/macpro-nftables.conf"
ssh "$MACPRO_HOST" 'nmcli connection show' > "$OUT_DIR/macpro-nm-connections.txt"
ssh "$MACPRO_HOST" 'sysctl net.ipv4.ip_forward' > "$OUT_DIR/macpro-sysctl.txt"

ssh "${PIZERO_SSH_USER}@${PIZERO_IP}" 'grep -n -C 4 -E "bootstrap_dns:|upstream_dns:|bind_hosts:" /opt/AdGuardHome/AdGuardHome.yaml' \
  > "$OUT_DIR/pizero-adguard-excerpt.yaml"

printf 'Snapshot salvato in: %s\n' "$OUT_DIR"
