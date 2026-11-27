# ~/.env.d/git.sh — risolve il git reale; esclude lo shim CLT su macOS
git_bin() {
  if [ -z "${GIT_BIN:-}" ]; then
    for _g in /usr/local/git/bin/git /usr/local/bin/git /opt/homebrew/bin/git /usr/bin/git; do
      [ -x "$_g" ] || continue
      if [ "$_g" = /usr/bin/git ] && [ "$(uname -s)" = Darwin ] \
         && [ ! -d /Library/Developer/CommandLineTools/usr/bin ]; then continue; fi
      GIT_BIN="$_g"; break
    done
    unset _g; export GIT_BIN
  fi
  printf '%s\n' "${GIT_BIN:-}"
}
git() { _b=$(git_bin); [ -n "$_b" ] || { printf 'git: assente\n' >&2; return 127; }; "$_b" "$@"; }
gs() { git status -sb "$@"; }
gl() { git log --oneline --decorate -12 "$@"; }
git_bin >/dev/null
