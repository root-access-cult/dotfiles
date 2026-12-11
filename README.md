# dotfiles

Ambiente di configurazione, inizializzazione e automazione modulare basato su **POSIX `sh`**, progettato per standardizzare postazioni e nodi di rete mantenendo separata la logica condivisa dalle impostazioni specifiche della macchina.

---

## Caratteristiche principali

* **Compatibilità POSIX `sh`:** backbone e script progettati per girare in shell POSIX (`sh` / `dash`), con gestione esplicita delle differenze comportamentali in `zsh` (come il word splitting locale sui moduli) e validazione sintattica/funzionale tramite `sh -n`, `dash -n` e smoke test.
* **Configurazione modulare a ruoli e moduli:** caricamento condizionato dei moduli in `env.d/` tramite `ENV_MODULES`, affiancato dalla definizione/derivazione dei parametri dei nodi (`env.nodes`) e dai ruoli (`workstation`, `compute`, ecc.).
* **Bootstrap, stato e verifica riavvio:** gestione dell'inizializzazione e della configurazione del nodo (`bootstrap.sh`, `setup-node.sh`) insieme a strumenti per salvare lo stato e verificare il comportamento dopo il riavvio (`snapshot.sh`, `verify-reboot.sh`).
* **Separazione tra configurazione condivisa e locale:** i file versionati definiscono la struttura e i default portabili, mentre i valori specifici del nodo o dell'ambiente locale restano fuori dal controllo versione.

---

## Architettura e struttura del repository

```text
.
├── env.posix            # Backbone condiviso POSIX (PATH, XDG, locale, moduli)
├── env.nodes            # Parametri e derivazione configurazione nodi
├── env.d/               # Moduli caricabili (git.sh, ssh.sh, net.sh, ai.sh,
│                        # gaming.sh, cluster.sh, forge.sh, sysctx.sh)
├── bootstrap.sh         # Bootstrap iniziale dell'ambiente e dei collegamenti
├── setup-node.sh        # Configurazione specifica del nodo
├── snapshot.sh          # Acquisizione snapshot di stato del sistema/ambiente
├── verify-reboot.sh     # Verifica post-riavvio
├── zshenv / zprofile / zshrc / profile   # Entry point di shell
└── tests/
    └── posix-smoke.sh   # Smoke test di compatibilità POSIX
