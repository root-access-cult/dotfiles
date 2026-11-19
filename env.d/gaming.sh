# ~/.env.d/gaming.sh — modulo gaming (macpro), softcoded
: "${GAMES_DIR:=$HOME/Games}"
: "${GAMES_WINDOWS_DIR:=$GAMES_DIR/Windows}"
: "${PREFIXES_DIR:=$GAMES_DIR/Prefixes}"
: "${LIBS_DIR:=$HOME/Libraries/gst-extra}"
: "${LOGS_DIR:=$HOME/logs/giochi}"
: "${SCRIPTS_DIR:=$HOME/.scripts}"
: "${GAMING_HOME:=$HOME}"
export GAMES_DIR GAMES_WINDOWS_DIR PREFIXES_DIR LIBS_DIR LOGS_DIR SCRIPTS_DIR GAMING_HOME
: "${WINEESYNC:=1}"; : "${WINEFSYNC:=1}"; : "${WINE_FULLSCREEN_FSR:=1}"
: "${UMU_LOG:=info}"; : "${DXVK_LOG_LEVEL:=error}"
export WINEESYNC WINEFSYNC WINE_FULLSCREEN_FSR UMU_LOG DXVK_LOG_LEVEL
unset WINEDEBUG
if [ "${GAMING_CUSTOM_LIBS:-0}" = 1 ] && [ -d "$LIBS_DIR" ]; then
  list_prepend LD_LIBRARY_PATH "$LIBS_DIR"
  list_prepend GST_PLUGIN_SYSTEM_PATH_1_0 "$LIBS_DIR"
  list_prepend GST_PLUGIN_PATH "$LIBS_DIR"
fi
if [ "$ENV_OS" = Linux ] && have pgrep; then
  _xpid=$(pgrep -x Xorg 2>/dev/null | head -n1)
  if [ -n "$_xpid" ]; then
    : "${DISPLAY:=:0}"; export DISPLAY
    if [ -z "${XAUTHORITY:-}" ]; then
      if [ -f "$HOME/.Xauthority" ]; then XAUTHORITY=$HOME/.Xauthority
      else
        _xauth=$(ps -ww -p "$_xpid" -o args= 2>/dev/null | tr ' ' '\n' \
                 | awk '/^-auth$/{getline; print; exit}')
        [ -n "$_xauth" ] && [ -f "$_xauth" ] && XAUTHORITY=$_xauth
      fi
      [ -n "${XAUTHORITY:-}" ] && export XAUTHORITY
    fi
    have xhost && xhost "+si:localuser:$ENV_USER" >/dev/null 2>&1
  fi
  unset _xpid _xauth
fi
:
# /usr/games: parity col vecchio .zshenv
if [ "$ENV_OS" = Linux ] && [ -d /usr/games ]; then
  case ":$PATH:" in *":/usr/games:"*) ;; *) PATH="$PATH:/usr/games"; export PATH ;; esac
fi
:
