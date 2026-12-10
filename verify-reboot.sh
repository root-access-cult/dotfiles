#!/bin/sh
set -eu

REPO_DIR="$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)"
[ -f "$REPO_DIR/env.nodes" ] && . "$REPO_DIR/env.nodes"
[ -f "$HOME/.env.nodes" ] && . "$HOME/.env.nodes"
[ -f "$HOME/.env.local" ] && . "$HOME/.env.local"

MACPRO_HOST="${MACPRO_HOST:-}"
PIZERO_HOST="${PIZERO_HOST:-pizero}"
PIZERO_IP="${PIZERO_IP:-}"
PIZERO_SSH_USER="${PIZERO_SSH_USER:-${ENV_USER:-}}"

[ -n "$MACPRO_HOST" ] || { printf 'MACPRO_HOST is not configured\n' >&2; exit 1; }
[ -n "$PIZERO_IP" ] || { printf 'PIZERO_IP is not configured\n' >&2; exit 1; }

printf '== [1/4] Bridge e porte su %s ==\n' "$MACPRO_HOST"
ssh "$MACPRO_HOST" 'ip -4 addr show br0; bridge link show'

printf '\n== [2/4] ip_forward e nftables su %s ==\n' "$MACPRO_HOST"
ssh "$MACPRO_HOST" 'sysctl net.ipv4.ip_forward; sudo systemctl is-enabled nftables; sudo systemctl is-active nftables; sudo nft list chain ip cluster prerouting'

printf '\n== [3/4] Indirizzi e servizi DNS su %s (%s) ==\n' "$PIZERO_HOST" "$PIZERO_IP"
ssh "${PIZERO_SSH_USER}@${PIZERO_IP}" 'ip -4 -o addr show eth0; ip route show default; systemctl is-active unbound AdGuardHome'

printf '\n== [4/4] Test DNS forzato e diretto su %s ==\n' "$PIZERO_IP"
DNS_TEST_IP="${DNS_TEST_IP:-1.1.1.1}"
nslookup google.com "$DNS_TEST_IP"
dig "@$PIZERO_IP" example.com +time=5 +tries=1
