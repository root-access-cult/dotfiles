# ~/.zprofile — zsh login-shell path setup; optional user directories only.
for _d in "$HOME/programs/forge" "$HOME/programs" "$HOME/.scripts" "$HOME/scripts" "$HOME/.local/bin"; do
  if [[ -d "$_d" ]]; then
    path=("$_d" ${path:#$_d})
  fi
done
unset _d
