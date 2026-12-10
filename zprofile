# ~/.zprofile — riallinea la precedenza del PATH su macOS dopo /etc/zprofile
if [[ "$ENV_OS" == "Darwin" ]]; then
  for _d in "$HOME/programs/forge" "$HOME/programs" "$HOME/.scripts" "$HOME/scripts" "$HOME/.local/bin"; do
    [[ -d "$_d" ]] && path=("$_d" ${path:#$_d})
  done
  unset _d
fi


if [ "$(uname -s)" = "Darwin" ]; then
case ":${PATH:-}:" in *":/opt/pkg/bin:"*) ;; *) PATH="/opt/pkg/bin:${PATH:-}" ;; esac
case ":${PATH:-}:" in *":/opt/pkg/sbin:"*) ;; *) PATH="/opt/pkg/sbin:${PATH:-}" ;; esac
export PATH
fi

if [ "$(uname -s)" = "Darwin" ]; then
PATH="/opt/pkg/sbin:/opt/pkg/bin:${PATH:-}"
export PATH
fi
