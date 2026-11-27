# ~/dotfiles/env.d/sysctx.sh
# Configurazione per sysctx (pipeline sistema → contesto AI).

# Pipeline
: "${SYSCTX_BASE:=$HOME/sysctx_reports}"
: "${BUNDLE_MAX:=30000}"
: "${BUNDLE_FILES:=15}"
export SYSCTX_BASE BUNDLE_MAX BUNDLE_FILES

# --- Prompt di sistema per ask.py ---
# Se SYSCTX_SYSTEM_PROMPT è non vuoto, vince su SYSCTX_PROMPT_FILE.
: "${SYSCTX_PROMPT_FILE:=$HOME/dotfiles/prompts/lowlevel-posix.md}"
: "${SYSCTX_SYSTEM_PROMPT:=}"
export SYSCTX_PROMPT_FILE SYSCTX_SYSTEM_PROMPT
