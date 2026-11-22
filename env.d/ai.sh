# ============================================================
# env.d/ai.sh
# Configurazione per AI locale (llama.cpp / llama-server).
# POSIX sh — niente bashismi.
# ============================================================

# --- Binario llama-server: auto-detect se non impostato ---
if [ -z "${LLAMA_BIN:-}" ] || [ ! -x "${LLAMA_BIN:-/nonexistent}" ]; then
    for _p in \
        "$HOME/workspace/forge/x86_64/llama.cpp/build/bin/llama-server" \
        "$HOME/workspace/forge/x86_64/llama.cpp/bin/llama-server" \
        "$HOME/workspace/forge/llama.cpp/build/bin/llama-server" \
        "$HOME/workspace/llama.cpp/build/bin/llama-server" \
        "$HOME/llama.cpp/build/bin/llama-server" \
        "/usr/local/bin/llama-server" \
        "/usr/bin/llama-server"
    do
        if [ -x "$_p" ]; then LLAMA_BIN="$_p"; break; fi
    done
    unset _p
fi
: "${LLAMA_BIN:=llama-server}"   # fallback: cerca nel PATH
export LLAMA_BIN

# --- Modello GGUF: auto-detect se non impostato ---
if [ -z "${LLAMA_MODEL_PATH:-}" ] || [ ! -f "${LLAMA_MODEL_PATH:-/nonexistent}" ]; then
    # 1. pattern diretto (models/*.gguf, HF cache snapshots/*.gguf)
    for _p in \
        "$HOME/models"/*.gguf \
        "$HOME/models"/*/*.gguf \
        "$HOME/models"/*/snapshots/*/*.gguf \
        "$HOME/models"/*/*/snapshots/*/*.gguf \
        "$HOME/workspace/forge/x86_64/llama.cpp/models"/*.gguf \
        "$HOME/workspace/forge/llama.cpp/models"/*.gguf
    do
        if [ -f "$_p" ]; then LLAMA_MODEL_PATH="$_p"; break; fi
    done
    # 2. fallback: find su $HOME, primo .gguf (lento ma definitivo)
    if [ -z "${LLAMA_MODEL_PATH:-}" ] && command -v find >/dev/null 2>&1; then
        LLAMA_MODEL_PATH=$(find "$HOME" -maxdepth 8 -name '*.gguf' -type f \
                            2>/dev/null | head -1)
    fi
    unset _p
fi
export LLAMA_MODEL_PATH

# --- Rete ---
: "${LLAMA_HOST:=127.0.0.1}"
export LLAMA_HOST
: "${LLAMA_PORT:=8080}"
export LLAMA_PORT
: "${LLAMA_URL:=http://${LLAMA_HOST}:${LLAMA_PORT}}"
export LLAMA_URL

# --- GPU / contesto ---
: "${LLAMA_NGL:=35}"
export LLAMA_NGL
: "${LLAMA_CTX:=32768}"
export LLAMA_CTX

# --- Default client ---
: "${LLAMA_TEMPERATURE:=0.2}"
export LLAMA_TEMPERATURE
: "${LLAMA_MAX_TOKENS:=2048}"
export LLAMA_MAX_TOKENS
: "${LLAMA_SYSTEM_PROMPT:=Sei un assistente tecnico esperto di sistemi Linux e sviluppo software. Rispondi in italiano, in modo conciso e concreto. Se il contesto non basta, dillo esplicitamente invece di inventare. Quando citi un file, usa il path completo tra backtick.}"
export LLAMA_SYSTEM_PROMPT
