# ~/.env.d/net.sh — detect generic local addresses without matching hostnames
_net_set_env_local() {
  key=$1
  value=$2
  [ -n "$value" ] || return 0
  env_local=$HOME/.env.local
  [ -f "$env_local" ] || { umask 077; : > "$env_local"; chmod 600 "$env_local"; }
  temp=$env_local.tmp.$$
  awk -v k="$key" -v v="$value" '
    BEGIN { updated=0 }
    $0 ~ ("^" k "=") { print k "=" v; updated=1; next }
    { print }
    END { if (!updated) print k "=" v }
  ' "$env_local" > "$temp" && mv -f "$temp" "$env_local"
  chmod 600 "$env_local"
}

net_discover_env() {
  os=$(uname -s 2>/dev/null || printf unknown)
  lan_ip=
  alt_ip=
  case "$os" in
    Linux)
      if command -v ip >/dev/null 2>&1; then
        lan_ip=$(ip -4 -o addr show scope global 2>/dev/null | awk '!/ lo / && $2 !~ /docker|virbr/ { split($4,a,"/"); print a[1]; exit }')
        alt_ip=$(ip -4 -o addr show scope global 2>/dev/null | awk '$2 ~ /^(thunderbolt|tb|bridge|br)/ { split($4,a,"/"); print a[1]; exit }')
      fi ;;
    Darwin)
      if command -v ifconfig >/dev/null 2>&1; then
        lan_ip=$(ifconfig 2>/dev/null | awk '/^[a-zA-Z0-9]+:/ { iface=$1; sub(/:/,"",iface) } /inet / && $2 != "127.0.0.1" && iface ~ /^en/ { print $2; exit }')
        alt_ip=$(ifconfig 2>/dev/null | awk '/^[a-zA-Z0-9]+:/ { iface=$1; sub(/:/,"",iface) } /inet / && $2 != "127.0.0.1" && iface ~ /^bridge/ { print $2; exit }')
      fi ;;
  esac
  [ -n "$lan_ip" ] && _net_set_env_local LOCAL_LAN_IP "$lan_ip"
  [ -n "$alt_ip" ] && _net_set_env_local LOCAL_ALT_IP "$alt_ip"
}
