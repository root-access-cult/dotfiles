# ~/.env.d/forge.sh — integrazione condizionale, path rilevato o overridabile
: "${FORGE_ROOT:=}"
if [ -z "$FORGE_ROOT" ]; then
  for _fr in "$HOME/forge" "$HOME/src/forge" "$HOME/workspace/forge"; do
    [ -d "$_fr/lib/sh" ] && { FORGE_ROOT="$_fr"; break; }
  done
  unset _fr
fi
[ -n "$FORGE_ROOT" ] && export FORGE_ROOT
case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) PATH="$HOME/.local/bin:$PATH"; export PATH ;; esac
[ -n "$FORGE_ROOT" ] && [ -f "$FORGE_ROOT/lib/sh/forge.sh" ] && . "$FORGE_ROOT/lib/sh/forge.sh"
