# ~/.env.d/cluster.sh — generic cluster operations
: "${CLUSTER_NODES:=}"
: "${CLUSTER_HUB:=}"
: "${CLUSTER_SELF:=}"
export CLUSTER_NODES CLUSTER_HUB CLUSTER_SELF

_cluster_ssh() {
  ssh -o ConnectTimeout=3 -o BatchMode=yes "$@"
}

_cluster_info() {
  printf '%s' '. "$HOME/.env.posix" >/dev/null 2>&1; '
  printf '%s' 'printf "%-11s %-7s %-8s %s cpu" "$NODE_ROLE" "$ENV_OS" "$ENV_ARCH" "$ENV_CPUS"'
}

cluster() {
  action=${1:-status}; [ "$#" -gt 0 ] && shift
  case "$action" in
    status)
      [ -n "$CLUSTER_NODES" ] || { printf 'No cluster nodes configured. Run setup-node.sh.\n'; return 0; }
      for node in $CLUSTER_NODES; do
        if [ "$node" = "$CLUSTER_SELF" ]; then
          printf '%-16s %s (local)\n' "$node" "$(sh -c "$(_cluster_info)")"
        elif result=$(_cluster_ssh "$node" "$(_cluster_info)" 2>/dev/null); then
          printf '%-16s %s\n' "$node" "$result"
        else
          printf '%-16s OFFLINE\n' "$node"
        fi
      done ;;
    exec|on)
      [ "$#" -ge 2 ] || { printf 'usage: cluster exec <node> <command> [args...]\n' >&2; return 2; }
      node=$1; shift
      if [ "$node" = "$CLUSTER_SELF" ]; then "$@"
      else _cluster_ssh "$node" "$(printf '%s ' "$@")"; fi ;;
    off)
      [ -x "$HOME/cluster-off.sh" ] && { "$HOME/cluster-off.sh"; return; }
      for node in $CLUSTER_NODES; do
        [ "$node" = "$CLUSTER_SELF" ] || { printf 'powering off %s...\n' "$node"; _cluster_ssh "$node" 'sudo poweroff' 2>/dev/null || :; }
      done ;;
    *) printf 'usage: cluster {status|exec <node> <command>|off}\n' >&2; return 1 ;;
  esac
}
