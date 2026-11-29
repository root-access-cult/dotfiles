# ~/.zprofile — riallinea la precedenza del PATH su macOS dopo /etc/zprofile
if [[ "$ENV_OS" == "Darwin" ]]; then
  for _d in "$HOME/programs/forge" "$HOME/programs" "$HOME/.scripts" "$HOME/scripts" "$HOME/.local/bin"; do
    [[ -d "$_d" ]] && path=("$_d" ${path:#$_d})
  done
  unset _d
fi

