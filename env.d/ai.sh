# ~/dotfiles/env.d/ai.sh
# Default per llama.cpp. Nessun path hardcoded.

# Rete
: "${LLAMA_ARG_HOST:=127.0.0.1}"
: "${LLAMA_ARG_PORT:=8080}"
export LLAMA_ARG_HOST LLAMA_ARG_PORT

# Thread e batch (calcolati automaticamente)
: "${LLAMA_ARG_THREADS:=$(nproc 2>/dev/null || sysctl -n hw.ncpu 2>/dev/null || echo 4)}"
: "${LLAMA_ARG_THREADS_BATCH:=$LLAMA_ARG_THREADS}"
: "${LLAMA_ARG_BATCH:=512}"
: "${LLAMA_ARG_UBATCH:=512}"
export LLAMA_ARG_THREADS LLAMA_ARG_THREADS_BATCH LLAMA_ARG_BATCH LLAMA_ARG_UBATCH

# Contesto e parallelismo (default per uso single‑user)
: "${LLAMA_ARG_CTX_SIZE:=4096}"
: "${LLAMA_ARG_N_PARALLEL:=1}"
export LLAMA_ARG_CTX_SIZE LLAMA_ARG_N_PARALLEL

# Memoria
: "${LLAMA_ARG_MMAP:=true}"
: "${LLAMA_ARG_MLOCK:=false}"
export LLAMA_ARG_MMAP LLAMA_ARG_MLOCK

# Flash Attention
: "${LLAMA_ARG_FLASH_ATTN:=auto}"
export LLAMA_ARG_FLASH_ATTN

# Jinja e Web UI
: "${LLAMA_ARG_JINJA:=true}"
: "${LLAMA_ARG_UI:=false}"
export LLAMA_ARG_JINJA LLAMA_ARG_UI

# Sampling di default
: "${LLAMA_ARG_TEMPERATURE:=0.2}"
: "${LLAMA_ARG_TOP_P:=0.95}"
export LLAMA_ARG_TEMPERATURE LLAMA_ARG_TOP_P
