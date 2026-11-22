# ~/.env.d/forge.sh — integrazione condizionale del toolchain forge
if [ -d "$HOME/.local/bin" ]; then
  case ":$PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *) PATH="$HOME/.local/bin:$PATH"; export PATH ;;
  esac
fi

if [ -f "$HOME/workspace/forge/etc/settings.conf" ]; then
  . "$HOME/workspace/forge/etc/settings.conf"
fi

if [ -f "$HOME/workspace/forge/lib/sh/forge.sh" ]; then
  . "$HOME/workspace/forge/lib/sh/forge.sh"
fi
