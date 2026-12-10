#!/bin/sh
set -eu

REPO=$(CDPATH= cd "$(dirname "$0")" && pwd)
[ -f "$HOME/.env.posix" ] && . "$HOME/.env.posix"
[ -f "$REPO/env.nodes" ] && . "$REPO/env.nodes"
[ -f "$HOME/.env.local" ] && . "$HOME/.env.local"

TARGET=${VERIFY_TARGET:-}
[ -n "$TARGET" ] || { printf 'VERIFY_TARGET not configured; run setup-node.sh.\n' >&2; exit 1; }

[ -n "${VERIFY_REMOTE_COMMAND:-}" ] && remote_command=$VERIFY_REMOTE_COMMAND || remote_command='uname -a; uptime'
printf '== Remote verification: %s ==\n' "$TARGET"
ssh "$TARGET" "$remote_command"

if [ -n "${DNS_TEST_TARGET:-}" ]; then
  printf '\n== DNS target: %s ==\n' "$DNS_TEST_TARGET"
  if command -v nslookup >/dev/null 2>&1; then
    nslookup example.com "$DNS_TEST_TARGET"
  elif command -v dig >/dev/null 2>&1; then
    dig "@$DNS_TEST_TARGET" example.com +time=5 +tries=1
  fi
fi
