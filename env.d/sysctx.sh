# ============================================================
# env.d/sysctx.sh
# Configurazione per sysctx (sistema → contesto per AI).
# Include solo variabili della pipeline. Le variabili AI (LLAMA_*)
# stanno in env.d/ai.sh — la pipeline base funziona anche senza.
# POSIX sh — niente bashismi. Override in env.locale se serve.
# ============================================================

# --- Dove vivono indice/archivio/storia ---
: "${SYSCTX_BASE:=$HOME/sysctx_reports}"
export SYSCTX_BASE

# --- Interprete Python (eredita PY globale se presente) ---
: "${SYSCTX_PY:=${PY:-python3}}"
export SYSCTX_PY

# --- Binari pipeline (relativi a ~/scripts/sysctx) ---
: "${SYSCTX_BUILD:=./build.py}"
export SYSCTX_BUILD

: "${SYSCTX_QUERY:=./query.py}"
export SYSCTX_QUERY

: "${SYSCTX_COMPARE:=./compare.py}"
export SYSCTX_COMPARE

: "${SYSCTX_BUNDLE:=./bundle.py}"
export SYSCTX_BUNDLE

: "${SYSCTX_ASK:=./ask.py}"
export SYSCTX_ASK

# --- bundle.py: default budget del contesto ---
: "${BUNDLE_MAX:=30000}"
export BUNDLE_MAX

: "${BUNDLE_FILES:=15}"
export BUNDLE_FILES
