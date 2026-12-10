#!/bin/sh
set -eu

# Resolve repository path using POSIX sh syntax; do not depend on GNU -- flags.
REPO=$(CDPATH= cd "$(dirname "$0")" && pwd)
"$REPO/bootstrap.sh"

HOST=$(uname -n 2>/dev/null || hostname 2>/dev/null || printf 'unknown')
USER_NAME=$(id -un 2>/dev/null || printf '')
printf '\nConfigurazione dotfiles per questa macchina: %s (%s/%s)\n' "$HOST" "$(uname -s)" "$(uname -m)"

# These are explicit local values, if setup is being rerun; no shared host
# assumptions are inferred from the machine name or network.
[ -f "$HOME/.env.nodes" ] && . "$HOME/.env.nodes"
[ -f "$HOME/.env.local" ] && . "$HOME/.env.local"

ask() {
  _label=$1
  _default=$2
  printf '%s [%s]: ' "$_label" "$_default"
  IFS= read -r _answer || _answer=
  ANSWER=${_answer:-$_default}
  case "$ANSWER" in
    *[!A-Za-z0-9._:/@+-]*)
      printf 'Valore non valido; sono ammessi lettere, cifre e . _ : / @ + -\n' >&2
      return 1 ;;
  esac
}

case "${NODE_ROLE:-}" in
  controller|compute|probe|lab|workstation) _role=$NODE_ROLE ;;
  *) _role=workstation ;;
esac
ask 'Ruolo (controller/compute/probe/lab/workstation)' "$_role"; ROLE=$ANSWER
case "$ROLE" in
  controller|compute|probe|lab|workstation) ;;
  *) printf 'Ruolo non valido.\n' >&2; exit 1 ;;
esac

ask 'Moduli shell (separati da spazi)' "${ENV_MODULES:-cluster}"; MODULES=$ANSWER
case "$MODULES" in *[!A-Za-z0-9_\ -]*) printf 'Elenco moduli non valido.\n' >&2; exit 1 ;; esac
ask 'Alias di questa macchina nel cluster' "${CLUSTER_SELF:-$HOST}"; SELF=$ANSWER

ask 'Alias host AIR (vuoto se non configurato)' "${AIR_HOST:-}"; AIR_HOST=$ANSWER
ask 'Indirizzo host AIR (vuoto se non configurato)' "${AIR_IP:-}"; AIR_IP=$ANSWER
ask 'Utente SSH AIR (vuoto se non configurato)' "${AIR_SSH_USER:-}"; AIR_SSH_USER=$ANSWER
ask 'Alias host MACPRO (vuoto se non configurato)' "${MACPRO_HOST:-}"; MACPRO_HOST=$ANSWER
ask 'Indirizzo host MACPRO (vuoto se non configurato)' "${MACPRO_IP:-}"; MACPRO_IP=$ANSWER
ask 'Utente SSH MACPRO (vuoto se non configurato)' "${MACPRO_SSH_USER:-}"; MACPRO_SSH_USER=$ANSWER
ask 'Alias host PIZERO (vuoto se non configurato)' "${PIZERO_HOST:-}"; PIZERO_HOST=$ANSWER
ask 'Indirizzo host PIZERO (vuoto se non configurato)' "${PIZERO_IP:-}"; PIZERO_IP=$ANSWER
ask 'Indirizzo Wi-Fi PIZERO (vuoto se non configurato)' "${PIZERO_WIFI_IP:-}"; PIZERO_WIFI_IP=$ANSWER
ask 'Utente SSH PIZERO (vuoto se non configurato)' "${PIZERO_SSH_USER:-}"; PIZERO_SSH_USER=$ANSWER
ask 'Subnet cluster (vuoto se non configurata)' "${CLUSTER_SUBNET:-}"; CLUSTER_SUBNET=$ANSWER
ask 'Gateway cluster (vuoto se non configurato)' "${CLUSTER_GW:-}"; CLUSTER_GW=$ANSWER
ask 'DNS cluster (vuoto se non configurato)' "${CLUSTER_DNS:-}"; CLUSTER_DNS=$ANSWER
ask 'IP Thunderbolt AIR (vuoto se non configurato)' "${AIR_TB_IP:-}"; AIR_TB_IP=$ANSWER
ask 'IP Thunderbolt MACPRO (vuoto se non configurato)' "${MACPRO_TB_IP:-}"; MACPRO_TB_IP=$ANSWER
ask 'Percorso file configurazione AdGuardHome (vuoto se non usato)' "${ADGUARD_CONFIG:-}"; ADGUARD_CONFIG=$ANSWER

umask 077
cat > "$HOME/.env.local" <<EOF
# Configurazione locale: generata da setup-node.sh; non versionare.
NODE_ROLE=$ROLE
ENV_MODULES="$MODULES"
CLUSTER_SELF=$SELF
AIR_HOST=$AIR_HOST
AIR_IP=$AIR_IP
AIR_SSH_USER=$AIR_SSH_USER
MACPRO_HOST=$MACPRO_HOST
MACPRO_IP=$MACPRO_IP
MACPRO_SSH_USER=$MACPRO_SSH_USER
PIZERO_HOST=$PIZERO_HOST
PIZERO_IP=$PIZERO_IP
PIZERO_WIFI_IP=$PIZERO_WIFI_IP
PIZERO_SSH_USER=$PIZERO_SSH_USER
CLUSTER_SUBNET=$CLUSTER_SUBNET
CLUSTER_GW=$CLUSTER_GW
CLUSTER_DNS=$CLUSTER_DNS
AIR_TB_IP=$AIR_TB_IP
MACPRO_TB_IP=$MACPRO_TB_IP
ADGUARD_CONFIG=$ADGUARD_CONFIG
EOF
chmod 600 "$HOME/.env.local"
printf '\nConfigurazione locale salvata in ~/.env.local (esclusa da Git).\n'

# Load the newly written local config and generate optional per-host SSH entries.
[ -f "$HOME/.env.posix" ] && . "$HOME/.env.posix"
[ -f "$REPO/env.d/ssh.sh" ] && . "$REPO/env.d/ssh.sh"
[ -f "$REPO/env.d/net.sh" ] && . "$REPO/env.d/net.sh"
command -v ssh_sync_env >/dev/null 2>&1 && ssh_sync_env
command -v net_discover_env >/dev/null 2>&1 && net_discover_env
