# ~/.env.d/cluster.sh — i 3 nodi come una macchina. POSIX.
: "${CLUSTER_NODES:=$AIR_HOST $MACPRO_HOST $PIZERO_HOST}"
: "${CLUSTER_HUB:=$MACPRO_HOST}"
: "${CLUSTER_SELF:=}"
export CLUSTER_NODES CLUSTER_HUB CLUSTER_SELF
_cluster_ssh() { ssh -o ConnectTimeout=3 -o BatchMode=yes "$@"; }
_cluster_info() {
  '. "$HOME/.env.posix"; printf "%-11s %-7s %-8s %s cpu" "$NODE_ROLE" "$ENV_OS" "$ENV_ARCH" "$ENV_CPUS"'
}
cluster() {
  _c=${1:-status}; [ $# -gt 0 ] && shift
  case "$_c" in
    status)
      for _n in $(printf '%s' "$CLUSTER_NODES"); do
        if [ "$_n" = "$CLUSTER_SELF" ]; then
          printf '%-8s %s  (locale)\n' "$_n" "$(sh -c "$(_cluster_info)")"
        elif _i=$(_cluster_ssh "$_n" "$(_cluster_info)" 2>/dev/null); then
          printf '%-8s %s\n' "$_n" "$_i"
        else
          printf '%-8s OFFLINE\n' "$_n"
        fi
      done ;;
    exec|on)
      _n=$1; shift
      if [ "$_n" = "$CLUSTER_SELF" ]; then sh -c ". \"$HOME/.env.posix\"; $*"
      else _cluster_ssh "$_n" ". \"\$HOME/.env.posix\"; $*"; fi ;;
    off)
      if [ -x "$HOME/cluster-off.sh" ]; then "$HOME/cluster-off.sh"; return; fi
      for _n in $(printf '%s' "$CLUSTER_NODES"); do
        [ "$_n" = "$CLUSTER_SELF" ] && continue
        echo "spengo $_n..."; _cluster_ssh "$_n" 'sudo poweroff' 2>/dev/null
      done ;;
    *)
      echo "uso: cluster {status | exec <nodo> <cmd> | off}"; return 1 ;;
  esac
  unset _c _n _i
}
