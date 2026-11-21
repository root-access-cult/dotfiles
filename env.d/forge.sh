# ~/.env.d/forge.sh — integrazione condizionale del toolchain forge
if [ -d "$HOME/.local/bin" ]; then
  case ":$PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *) PATH="$HOME/.local/bin:$PATH"; export PATH ;;
  esac
fi

if [ -f "$HOME/forge/lib/sh/forge.sh" ]; then
  . "$HOME/forge/lib/sh/forge.sh"
fi
