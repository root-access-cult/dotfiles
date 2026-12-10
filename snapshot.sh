#!/bin/sh
set -eu

REPO_DIR="$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)"

for cfg in "$REPO_DIR/env.nodes" "$REPO_DIR/env.d/cluster.sh"; do
  [ -r "$cfg" ] || continue
  while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in
      ''|'#'*|'export '*) continue ;;
      [A-Za-z_][A-Za-z0-9_]*=*)
        eval "$line"
        ;;
    esac
  done < "$cfg"
done

MACPRO_HOST="${MACPRO_HOST:-macpro}"
PIZERO_IP="${PIZERO_IP:-10.200.0.4}"
SNAPSHOT_BASE="${DOTFILES_SNAPSHOT_DIR:-${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/snapshots}"
OUT_DIR="${1:-$SNAPSHOT_BASE/$(date +%Y%m%d-%H%M%S)}"

mkdir -p "$OUT_DIR"

ssh "$MACPRO_HOST" 'sudo nft list ruleset' > "$OUT_DIR/macpro-nftables.conf"
ssh "$MACPRO_HOST" 'nmcli connection show' > "$OUT_DIR/macpro-nm-connections.txt"
ssh "$MACPRO_HOST" 'sysctl net.ipv4.ip_forward' > "$OUT_DIR/macpro-sysctl.txt"

ssh "root@$PIZERO_IP" 'grep -n -C 4 -E "bootstrap_dns:|upstream_dns:|bind_hosts:" /opt/AdGuardHome/AdGuardHome.yaml' \
  > "$OUT_DIR/pizero-adguard-excerpt.yaml"

printf 'Snapshot salvato in: %s\n' "$OUT_DIR"
