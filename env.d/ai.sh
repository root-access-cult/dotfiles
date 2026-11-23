# ============================================================
# env.d/ai.sh
# Configurazione per AI locale (llama.cpp / llama-server).
# POSIX sh + zsh-safe: nessun glob non quotato.
# ============================================================

# --- Binario llama-server: auto-detect se non impostato ---
if [ -z "${LLAMA_BIN:-}" ] || [ ! -x "${LLAMA_BIN:-/nonexistent}" ]; then
    LLAMA_BIN=""
    for _p in \
        "$HOME/workspace/forge/x86_64/llama.cpp/build/bin/llama-server" \
        "$HOME/workspace/forge/x86_64/llama.cpp/bin/llama-server" \
        "$HOME/workspace/forge/llama.cpp/build/bin/llama-server" \
        "$HOME/workspace/llama.cpp/build/bin/llama-server" \
        "$HOME/llama.cpp/build/bin/llama-server" \
        "/usr/local/bin/llama-server" \
        "/usr/bin/llama-server"
    do
        [ -x "$_p" ] && { LLAMA_BIN="$_p"; break; }
    done
    unset _p
fi
: "${LLAMA_BIN:=llama-server}"   # fallback: cerca nel PATH
export LLAMA_BIN

# --- Modello GGUF: auto-detect se non impostato ---
if [ -z "${LLAMA_MODEL_PATH:-}" ] || [ ! -f "${LLAMA_MODEL_PATH:-/nonexistent}" ]; then
    LLAMA_MODEL_PATH=""
    # 1. find mirato su directory note
    for _dir in \
        "$HOME/models" \
        "$HOME/workspace/forge/x86_64/llama.cpp/models" \
        "$HOME/workspace/forge/llama.cpp/models"
    do
        [ -d "$_dir" ] || continue
        _hit=$(find "$_dir" -maxdepth 4 -name '*.gguf' -type f 2>/dev/null | head -1)
        if [ -n "$_hit" ]; then
            LLAMA_MODEL_PATH="$_hit"
            break
        fi
    done
    unset _dir _hit
    # 2. fallback: find completo su $HOME (lento, ultima spiaggia)
    if [ -z "$LLAMA_MODEL_PATH" ] && command -v find >/dev/null 2>&1; then
        LLAMA_MODEL_PATH=$(find "$HOME" -maxdepth 8 -name '*.gguf' -type f 2>/dev/null | head -1)
    fi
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

# --- Default client (ask.py etc.) ---
: "${LLAMA_TEMPERATURE:=0.2}"
export LLAMA_TEMPERATURE
: "${LLAMA_MAX_TOKENS:=2048}"
export LLAMA_MAX_TOKENS
: "${LLAMA_SYSTEM_PROMPT:=Sei un assistente tecnico esperto di sistemi Linux e sviluppo software. Rispondi in italiano, in modo conciso e concreto. Se il contesto non basta, dillo esplicitamente invece di inventare. Quando citi un file, usa il path completo tra backtick.}"
export LLAMA_SYSTEM_PROMPT

# --- LD_LIBRARY_PATH: libllama*.so / libggml*.so vivono accanto a llama-server ---
if [ -n "${LLAMA_BIN:-}" ] && [ -x "$LLAMA_BIN" ]; then
    _llama_dir=$(dirname "$LLAMA_BIN")
    case ":${LD_LIBRARY_PATH:-}:" in
        *":$_llama_dir:"*) : ;;
        *) LD_LIBRARY_PATH="$_llama_dir${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}" ;;
    esac
    export LD_LIBRARY_PATH
    unset _llama_dir
fi

# --- CPU tuning defaults (sovrascrivibili in env.local) ---
: "${LLAMA_THREADS:=4}"
: "${LLAMA_BATCH:=512}"
: "${LLAMA_UBATCH:=512}"
: "${LLAMA_FLASH_ATTN:=off}"
: "${LLAMA_EXTRA_ARGS:=}"

# --- KV cache quantization (opzionale, off di default per compatibilità) ---
: "${LLAMA_KV_QUANT:=}"
