# ~/.env.d/net.sh — rilevamento IP portabile (POSIX) e aggiornamento ~/.env.local

_net_set_env_local() {
_key="$1"
_val="$2"
_env_local="${HOME}/.env.local"

[ -n "$_val" ] || return 0
[ -f "$_env_local" ] || { : > "$_env_local"; chmod 600 "$_env_local"; }

_tmp="${_env_local}.tmp.$$"
awk -v k="$_key" -v v="$_val" '
BEGIN { updated = 0 }
$0 ~ ("^" k "=") {
  print k "=\"" v "\""
  updated = 1
  next
}
{ print }
END {
  if (!updated) print k "=\"" v "\""
}
' "$_env_local" > "$_tmp" && mv -f "$_tmp" "$_env_local"
chmod 600 "$_env_local"
}

net_discover_env() {
_os="$(uname -s 2>/dev/null || echo unknown)"
_tb_ip=""
_lan_ip=""

case "$_os" in
Linux)
  if command -v ip >/dev/null 2>&1; then
    _tb_ip="$(ip -4 -o addr show scope global 2>/dev/null | awk '$2 ~ /^(thunderbolt|tb)/ { split($4, a, "/"); print a[1]; exit }')"
    _lan_ip="$(ip -4 -o addr show scope global 2>/dev/null | awk '$2 !~ /^(thunderbolt|tb|lo|docker|virbr)/ { split($4, a, "/"); print a[1]; exit }')"
  fi
  ;;
Darwin)
  if command -v ifconfig >/dev/null 2>&1; then
    _tb_ip="$(ifconfig 2>/dev/null | awk '
      /^[a-zA-Z0-9]+:/ { iface=$1; sub(/:/, "", iface) }
      /inet / && $2 != "127.0.0.1" && iface ~ /^bridge/ { print $2; exit }
    ')"
    _lan_ip="$(ifconfig 2>/dev/null | awk '
      /^[a-zA-Z0-9]+:/ { iface=$1; sub(/:/, "", iface) }
      /inet / && $2 != "127.0.0.1" && iface ~ /^en[0-9]+$/ { print $2; exit }
    ')"
  fi
  ;;
esac

_hostname="$(hostname -s 2>/dev/null || hostname 2>/dev/null || echo unknown)"
case "$_hostname" in
*MacBook-Air*|*air*)
  [ -n "$_tb_ip" ] && _net_set_env_local "AIR_TB_IP" "$_tb_ip"
  [ -n "$_lan_ip" ] && _net_set_env_local "AIR_LAN_IP" "$_lan_ip"
  ;;
*macpro*)
  [ -n "$_tb_ip" ] && _net_set_env_local "MACPRO_TB_IP" "$_tb_ip"
  [ -n "$_lan_ip" ] && _net_set_env_local "MACPRO_LAN_IP" "$_lan_ip"
  ;;
*pizero*)
  [ -n "$_lan_ip" ] && _net_set_env_local "PIZERO_IP" "$_lan_ip"
  ;;
esac

[ -f "${HOME}/.env.posix" ] && . "${HOME}/.env.posix"
command -v ssh_sync_env >/dev/null 2>&1 && ssh_sync_env
}
