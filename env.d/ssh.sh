# ~/.env.d/ssh.sh — genera ~/.ssh/config.env.generated dalla mappa env
ssh_sync_env() {
  _d="$HOME/.ssh"; _g="$_d/config.env.generated"; _l="$_d/config.local"
  _id="${SSH_IDENTITY_FILE:-$_d/id_ed25519}"
  mkdir -p "$_d"; chmod 700 "$_d"
  [ -f "$_l" ] || { : > "$_l"; chmod 600 "$_l"; }
  _t="$_g.tmp.$$"
  {
    printf '# Generato da ssh_sync_env — non modificare a mano\n\n'
    for _spec in "$MACPRO_HOST|$MACPRO_IP|$MACPRO_SSH_USER|macpro-tb" \
                 "$PIZERO_HOST|$PIZERO_IP|$PIZERO_SSH_USER|" \
                 "$AIR_HOST|$AIR_IP|$AIR_SSH_USER|"; do
      _h=${_spec%%|*}; _r=${_spec#*|}
      _i=${_r%%|*}; _r=${_r#*|}
      _u=${_r%%|*}; _a=${_r#*|}
      printf 'Host %s%s\n  HostName %s\n  User %s\n' \
             "$_h" "${_a:+ $_a}" "$_i" "$_u"
      printf '  IdentityFile %s\n  ServerAliveInterval 60\n  ServerAliveCountMax 3\n  StrictHostKeyChecking accept-new\n\n' "$_id"
    done
    printf 'Host %s-wifi\n  HostName %s\n  User %s\n  IdentityFile %s\n  StrictHostKeyChecking accept-new\n' \
           "$PIZERO_HOST" "$PIZERO_WIFI_IP" "$PIZERO_SSH_USER" "$_id"
  } > "$_t"
  mv -f "$_t" "$_g"; chmod 600 "$_g"
  unset _d _g _l _id _t _spec _h _r _i _u _a
}
