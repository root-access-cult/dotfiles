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

printf '== [1/4] Bridge e porte su %s ==\n' "$MACPRO_HOST"
ssh "$MACPRO_HOST" 'ip -4 addr show br0; bridge link show'

printf '\n== [2/4] ip_forward e nftables su %s ==\n' "$MACPRO_HOST"
ssh "$MACPRO_HOST" 'sysctl net.ipv4.ip_forward; sudo systemctl is-enabled nftables; sudo systemctl is-active nftables; sudo nft list chain ip cluster prerouting'

printf '\n== [3/4] Indirizzi e servizi DNS su pizero (%s) ==\n' "$PIZERO_IP"
ssh "root@$PIZERO_IP" 'ip -4 -o addr show eth0; ip route show default; systemctl is-active unbound AdGuardHome'

printf '\n== [4/4] Test DNS forzato verso 1.1.1.1 e diretto su %s ==\n' "$PIZERO_IP"
nslookup google.com 1.1.1.1
dig "@$PIZERO_IP" example.com +time=5 +tries=1
