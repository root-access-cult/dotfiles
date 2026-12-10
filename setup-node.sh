#!/bin/sh
set -eu
REPO=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
HOST=$(uname -n)
printf '\n== Nodo: %s (%s/%s) ==\n' "$HOST" "$(uname -s)" "$(uname -m)"
case "${NODE_ROLE:-}" in
  controller|compute|probe|lab|workstation) drole=$NODE_ROLE ;;
  *) drole=workstation ;;
esac
case "$HOST" in
  *[Aa]ir*|*[Mm]ac[Bb]ook*) [ "${NODE_ROLE:-}" ] || drole=controller ;;
  *[Mm]ac[Pp]ro*) [ "${NODE_ROLE:-}" ] || drole=compute ;;
  *[Pp]i[Zz]ero*) [ "${NODE_ROLE:-}" ] || drole=probe ;;
esac
dmods="${ENV_MODULES:-cluster}"
printf 'Ruolo [%s]: ' "$drole"; read -r r; ROLE=${r:-$drole}
printf 'Moduli [%s]: ' "$dmods"; read -r m; MODS=${m:-$dmods}
dself=$(printf '%s' "$HOST" | tr '[:upper:]' '[:lower:]' | cut -d. -f1)
printf 'Alias cluster [%s]: ' "$dself"; read -r s; SELF=${s:-$dself}

cat > "$HOME/.env.local" <<EOF
# ~/.env.local — host-specific values; never committed
NODE_ROLE=$ROLE
ENV_MODULES="$MODS"
CLUSTER_SELF=$SELF
EOF
printf '\n~/.env.local:\n'; cat "$HOME/.env.local"; printf '\n'
"$REPO/bootstrap.sh"

set +e
[ -f "$HOME/.env.posix" ] && . "$HOME/.env.posix"
[ -f "$REPO/env.d/ssh.sh" ] && . "$REPO/env.d/ssh.sh"
[ -f "$REPO/env.d/net.sh" ] && . "$REPO/env.d/net.sh"
set -e

command -v net_discover_env >/dev/null 2>&1 && net_discover_env
command -v ssh_sync_env >/dev/null 2>&1 && ssh_sync_env
