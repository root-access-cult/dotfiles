# ~/.env.d/ssh.sh — genera ~/.ssh/config.env.generated dalla mappa env
ssh_sync_env() {
  _d="$HOME/.ssh"; _g="$_d/config.env.generated"
  _id="${SSH_IDENTITY_FILE:-$_d/id_ed25519}"
  mkdir -p "$_d"; chmod 700 "$_d"
  [ -f "$_d/config.local" ] || { : > "$_d/config.local"; chmod 600 "$_d/config.local"; }
  _t="$_g.tmp.$$"
  {
    printf '# Generato da ssh_sync_env — non modificare a mano\n\n'
    printf 'Host %s macpro-tb\n  HostName %s\n  User %s\n' \
      "${MACPRO_HOST:-macpro}" "${MACPRO_IP:-10.200.0.2}" "${MACPRO_SSH_USER:-player}"
    printf '  IdentityFile %s\n  ServerAliveInterval 60\n  ServerAliveCountMax 3\n  StrictHostKeyChecking accept-new\n\n' "$_id"
    printf 'Host %s\n  HostName %s\n  User %s\n' \
      "${PIZERO_HOST:-pizero}" "${PIZERO_IP:-10.200.0.4}" "${PIZERO_SSH_USER:-root}"
    printf '  IdentityFile %s\n  ServerAliveInterval 60\n  ServerAliveCountMax 3\n  StrictHostKeyChecking accept-new\n\n' "$_id"
    printf 'Host %s\n  HostName %s\n  User %s\n' \
      "${AIR_HOST:-air}" "${AIR_IP:-10.200.0.1}" "${AIR_SSH_USER:-nicoladeblasio}"
    printf '  IdentityFile %s\n  ServerAliveInterval 60\n  StrictHostKeyChecking accept-new\n\n' "$_id"
    printf 'Host pizero-wifi\n  HostName %s\n  User %s\n  IdentityFile %s\n  StrictHostKeyChecking accept-new\n' \
      "${PIZERO_WIFI_IP:-192.168.0.109}" "${PIZERO_SSH_USER:-root}" "$_id"
  } > "$_t"
  mv -f "$_t" "$_g"; chmod 600 "$_g"
  unset _d _g _id _t
}
