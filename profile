# ~/.profile — login sh/bash
[ -f "$HOME/.env.posix" ] && . "$HOME/.env.posix"
if [ -n "${BASH_VERSION:-}" ]; then
  case "$-" in *i*) [ -f "$HOME/.bashrc" ] && . "$HOME/.bashrc" ;; esac
fi
