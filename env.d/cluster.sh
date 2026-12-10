# ~/.env.d/cluster.sh
: "${CLUSTER_NODES:=${AIR_HOST:-} ${MACPRO_HOST:-} ${PIZERO_HOST:-}}"
: "${CLUSTER_HUB:=${MACPRO_HOST:-}}"
: "${CLUSTER_SELF:=}"
export CLUSTER_NODES CLUSTER_HUB CLUSTER_SELF
_cluster_ssh() { ssh -o ConnectTimeout=3 -o BatchMode=yes "$@"; }
_cluster_info() {
  printf '%s' '. "$HOME/.env.posix"; '
  printf '%s' 'printf "%-11s %-7s %-8s %s cpu" "$NODE_ROLE" "$ENV_OS" "$ENV_ARCH" "$ENV_CPUS"'
}
cluster() {
  _c=${1:-status}
  [ "$#" -gt 0 ] && shift
  case "$_c" in
    status)
      if [ -z "${CLUSTER_NODES:-}" ]; then
        printf 'Nessun nodo configurato; esegui setup-node.sh.\n'
        return 0
      fi
      for _n in $CLUSTER_NODES; do
        if [ "$_n" = "$CLUSTER_SELF" ]; then
          printf '%-16s %s (locale)\n' "$_n" "$(sh -c "$(_cluster_info)")"
        elif _i=$(_cluster_ssh "$_n" "$(_cluster_info)" 2>/dev/null); then
          printf '%-16s %s\n' "$_n" "$_i"
        else
          printf '%-16s OFFLINE\n' "$_n"
        fi
      done ;;
    exec|on)
      [ "$#" -ge 2 ] || { printf 'uso: cluster exec <nodo> <comando> [argomenti...]\n' >&2; return 2; }
      _n=$1
      shift
      if [ "$_n" = "$CLUSTER_SELF" ]; then
        "$@"
      else
        _cluster_ssh "$_n" "$(printf '%s ' "$@")"
      fi ;;
    off)
      if [ -x "$HOME/cluster-off.sh" ]; then
        "$HOME/cluster-off.sh"
        return
      fi
      for _n in $CLUSTER_NODES; do
        [ "$_n" = "$CLUSTER_SELF" ] && continue
        printf 'spengo %s...\n' "$_n"
        _cluster_ssh "$_n" 'sudo poweroff' 2>/dev/null || :
      done ;;
    *)
      printf 'uso: cluster {status | exec <nodo> <comando> | off}\n' >&2
      return 1 ;;
  esac
}
