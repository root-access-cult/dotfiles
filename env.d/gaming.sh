# ~/.env.d/gaming.sh — gaming defaults, overridable by ~/.env.local
: "${GAMES_DIR:=$HOME/Games}"
: "${GAMES_WINDOWS_DIR:=$GAMES_DIR/Windows}"
: "${PREFIXES_DIR:=$GAMES_DIR/Prefixes}"
: "${LIBS_DIR:=$HOME/Libraries/gst-extra}"
: "${LOGS_DIR:=$HOME/logs/games}"
: "${SCRIPTS_DIR:=$HOME/.scripts}"
: "${GAMING_HOME:=$HOME}"
export GAMES_DIR GAMES_WINDOWS_DIR PREFIXES_DIR LIBS_DIR LOGS_DIR SCRIPTS_DIR GAMING_HOME

: "${WINEESYNC:=1}"; : "${WINEFSYNC:=1}"; : "${WINE_FULLSCREEN_FSR:=1}"
: "${UMU_LOG:=info}"; : "${DXVK_LOG_LEVEL:=error}"
export WINEESYNC WINEFSYNC WINE_FULLSCREEN_FSR UMU_LOG DXVK_LOG_LEVEL
unset WINEDEBUG

if [ "${GAMING_CUSTOM_LIBS:-0}" = 1 ] && [ -d "$LIBS_DIR" ]; then
  for variable in LD_LIBRARY_PATH GST_PLUGIN_SYSTEM_PATH_1_0 GST_PLUGIN_PATH; do
    eval "_value=\${$variable:-}"
    if [ -n "$_value" ]; then eval "$variable=\"$LIBS_DIR:\$_value\""; else eval "$variable=\"$LIBS_DIR\""; fi
    eval "export $variable"
  done
fi
