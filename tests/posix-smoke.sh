#!/bin/sh
# Syntax smoke test for repository scripts intended for POSIX sh.
set -eu
REPO=$(CDPATH= cd "$(dirname "$0")/.." && pwd)
for file in \
  "$REPO/bootstrap.sh" \
  "$REPO/setup-node.sh" \
  "$REPO/snapshot.sh" \
  "$REPO/verify-reboot.sh" \
  "$REPO/env.posix" \
  "$REPO/env.nodes" \
  "$REPO/profile" \
  "$REPO/gaming.env.compat" \
  "$REPO"/env.d/*.sh
 do
  sh -n "$file"
  if command -v dash >/dev/null 2>&1; then dash -n "$file"; fi
done
printf 'POSIX shell syntax checks passed.\n'
