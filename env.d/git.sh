# ============================================================
# env.d/git.sh
# Configurazione git: env vars + sane defaults per l'utente.
# POSIX sh — niente bashismi. Idempotente.
# ============================================================

# 1. Permetti a git di risalire oltre i mount point per trovare .git
#    (repo in /tmp, bind mount, overlay, symlink cross-fs)
: "${GIT_DISCOVERY_ACROSS_FILESYSTEM:=1}"
export GIT_DISCOVERY_ACROSS_FILESYSTEM

# 2. Applica sane defaults (solo se git è presente)
#    Ogni check evita di riscrivere la config a ogni shell.
if command -v git >/dev/null 2>&1; then
    # pull sempre con rebase: evita merge commit inutili sui repo personali
    [ "$(git config --global --get pull.rebase 2>/dev/null)" = "true" ] \
        || git config --global pull.rebase true

    # push del branch corrente su origin con stesso nome
    [ "$(git config --global --get push.default 2>/dev/null)" = "current" ] \
        || git config --global push.default current

    # pulisci ref remote cancellati ad ogni fetch
    [ "$(git config --global --get fetch.prune 2>/dev/null)" = "true" ] \
        || git config --global fetch.prune true

    # branch iniziale: main (non master)
    [ "$(git config --global --get init.defaultBranch 2>/dev/null)" = "main" ] \
        || git config --global init.defaultBranch main

    # rerere: memorizza come hai risolto i conflitti e li riapplica
    [ "$(git config --global --get rerere.enabled 2>/dev/null)" = "true" ] \
        || git config --global rerere.enabled true

    # mostra sempre il branch nel prompt di git status
    [ "$(git config --global --get status.showUntrackedFiles 2>/dev/null)" = "normal" ] \
        || true   # placeholder: già default
fi
