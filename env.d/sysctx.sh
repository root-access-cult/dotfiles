# ~/.env.d/sysctx.sh
# Configurazione per sysctx (pipeline sistema → contesto AI).

: "${SYSCTX_BASE:=$HOME/sysctx_reports}"
: "${BUNDLE_MAX:=30000}"
: "${BUNDLE_FILES:=15}"
export SYSCTX_BASE BUNDLE_MAX BUNDLE_FILES

: "${DOTFILES_DIR:=$HOME/dotfiles}"
: "${SYSCTX_PROMPT_FILE:=$DOTFILES_DIR/prompts/lowlevel-posix.md}"
: "${SYSCTX_SYSTEM_PROMPT:=}"
export DOTFILES_DIR SYSCTX_PROMPT_FILE SYSCTX_SYSTEM_PROMPT
