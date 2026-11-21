# ~/.env.d/ssh.sh — generazione POSIX e gestione host SSH locali senza duplicati

ssh_sync_env() {
_ssh_dir="${HOME}/.ssh"
_gen_file="${_ssh_dir}/config.env.generated"
_local_file="${_ssh_dir}/config.local"
_id_file="${SSH_IDENTITY_FILE:-${_ssh_dir}/id_ed25519}"
_macpro_ip="${MACPRO_TB_IP:-${MACPRO_IP:-10.200.1.2}}"
_macpro_user="${MACPRO_SSH_USER:-player}"
_pizero_ip="${PIZERO_IP:-192.168.0.109}"
_pizero_user="${PIZERO_SSH_USER:-root}"

mkdir -p "$_ssh_dir"
chmod 700 "$_ssh_dir"

[ -f "$_local_file" ] || { : > "$_local_file"; chmod 600 "$_local_file"; }

_tmp_gen="${_gen_file}.tmp.$$"
cat <<CFG > "$_tmp_gen"
# Generato automaticamente da ssh_sync_env — non modificare a mano (usa ~/.env.local o ~/.ssh/config.local)
Host macpro macpro-tb
HostName ${_macpro_ip}
User ${_macpro_user}
IdentityFile ${_id_file}
ServerAliveInterval 60
ServerAliveCountMax 3
StrictHostKeyChecking accept-new

Host pizero
HostName ${_pizero_ip}
User ${_pizero_user}
IdentityFile ${_id_file}
ServerAliveInterval 60
ServerAliveCountMax 3
StrictHostKeyChecking accept-new
CFG
mv -f "$_tmp_gen" "$_gen_file"
chmod 600 "$_gen_file"
}

_ssh_has_host_alias() {
_file="$1"
_alias="$2"
[ -f "$_file" ] || return 1
awk -v target="$_alias" '
/^[[:space:]]*Host[[:space:]]+/ {
  for (i = 2; i <= NF; i++) {
    if ($i == target) {
      found = 1
      exit
    }
  }
}
END { exit (found ? 0 : 1) }
' "$_file"
}

ssh_add_local_host() {
_alias="$1"
_host="$2"
_user="${3:-$USER}"
_id="${4:-${SSH_IDENTITY_FILE:-$HOME/.ssh/id_ed25519}}"
_local_cfg="${HOME}/.ssh/config.local"

[ -n "$_alias" ] && [ -n "$_host" ] || {
printf 'Uso: ssh_add_local_host <alias> <ip_o_host> [user] [identity_file]\n' >&2
return 1
}

mkdir -p "${HOME}/.ssh"
chmod 700 "${HOME}/.ssh"
[ -f "$_local_cfg" ] || { : > "$_local_cfg"; chmod 600 "$_local_cfg"; }

if _ssh_has_host_alias "$_local_cfg" "$_alias"; then
printf 'Host "%s" già presente in %s (nessun duplicato aggiunto)\n' "$_alias" "$_local_cfg"
return 0
fi

printf '\nHost %s\n    HostName %s\n    User %s\n    IdentityFile %s\n    ServerAliveInterval 60\n    ServerAliveCountMax 3\n    StrictHostKeyChecking accept-new\n' \
"$_alias" "$_host" "$_user" "$_id" >> "$_local_cfg"
chmod 600 "$_local_cfg"
}
