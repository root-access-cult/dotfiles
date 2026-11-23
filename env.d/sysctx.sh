# ============================================================
# env.d/sysctx.sh
# Configurazione per sysctx (pipeline sistema → contesto AI).
# NON contiene path di binari (sono interni a sysctx.sh).
# POSIX sh — niente bashismi. Override in env.local se serve.
# ============================================================

# --- Dove vivono indice/archivio/storia ---
: "${SYSCTX_BASE:=$HOME/sysctx_reports}"
export SYSCTX_BASE

# --- Interprete Python (eredita PY globale se presente) ---
: "${SYSCTX_PY:=${PY:-python3}}"
export SYSCTX_PY

# --- bundle.py: default budget del contesto ---
: "${BUNDLE_MAX:=30000}"
export BUNDLE_MAX

: "${BUNDLE_FILES:=15}"
export BUNDLE_FILES
