#!/bin/sh
set -eu
REPO=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
HOST=$(uname -n)
printf '\n== Nodo: %s (%s/%s) ==\n' "$HOST" "$(uname -s)" "$(uname -m)"
case "$HOST" in
  *[Aa]ir*|*[Mm]ac[Bb]ook*) drole=controller; dmods="cluster" ;;
  *macpro*|*[Mm]ac[Pp]ro*) drole=compute; dmods="gaming cluster" ;;
  *pizero*|*[Pp]i[Zz]ero*) drole=probe; dmods="cluster" ;;
  *) drole=workstation; dmods="cluster" ;;
esac
printf 'Ruolo [%s]: ' "$drole"; read -r r; ROLE=${r:-$drole}
printf 'Moduli [%s]: ' "$dmods"; read -r m; MODS=${m:-$dmods}
dself=$(printf '%s' "$HOST" | tr '[:upper:]' '[:lower:]' | cut -d. -f1)
[ "$dself" = "macbook-air" ] && dself=air
printf 'Alias cluster [%s]: ' "$dself"; read -r s; SELF=${s:-$dself}
cat > "$HOME/.env.local" <<EOF
# ~/.env.local — solo questo nodo ($HOST). Mai nel git.
NODE_ROLE=$ROLE
ENV_MODULES="$MODS"
CLUSTER_SELF=$SELF
EOF
printf '\n~/.env.local:\n'; cat "$HOME/.env.local"; printf '\n'
"$REPO/bootstrap.sh"
