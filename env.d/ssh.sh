# ~/.env.d/ssh.sh — generazione POSIX e softcoded di ~/.ssh/config.env.generated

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

cat <<CFG > "$_gen_file"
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

chmod 600 "$_gen_file"
}
