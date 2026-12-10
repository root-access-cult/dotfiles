#!/bin/sh
set -eu

REPO=$(CDPATH= cd "$(dirname "$0")" && pwd)
[ -f "$HOME/.env.posix" ] && . "$HOME/.env.posix"
[ -f "$REPO/env.nodes" ] && . "$REPO/env.nodes"
[ -f "$HOME/.env.local" ] && . "$HOME/.env.local"

SNAPSHOT_TARGET=${SNAPSHOT_TARGET:-}
SNAPSHOT_COMMAND=${SNAPSHOT_COMMAND:-}
SNAPSHOT_BASE=${DOTFILES_SNAPSHOT_DIR:-${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/snapshots}
OUT_DIR=${1:-$SNAPSHOT_BASE/$(date +%Y%m%d-%H%M%S)}

[ -n "$SNAPSHOT_TARGET" ] || { printf 'SNAPSHOT_TARGET not configured; run setup-node.sh.\n' >&2; exit 1; }
[ -n "$SNAPSHOT_COMMAND" ] || { printf 'SNAPSHOT_COMMAND not configured; run setup-node.sh.\n' >&2; exit 1; }
mkdir -p "$OUT_DIR"
ssh "$SNAPSHOT_TARGET" "$SNAPSHOT_COMMAND" > "$OUT_DIR/snapshot.txt"
printf 'Snapshot saved to: %s\n' "$OUT_DIR"
