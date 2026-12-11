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
```

### Componenti principali

* **`env.posix`:** definisce il `PATH` di base, rileva sistema operativo, architettura, host, utente e numero di CPU, imposta le variabili XDG (`XDG_CONFIG_HOME`, `XDG_CACHE_HOME`, `XDG_DATA_HOME`, `XDG_STATE_HOME`), configura `EDITOR` e `LANG` con fallback verificati, applica eventuali derivazioni dei nodi e carica i moduli elencati in `ENV_MODULES`.
* **`env.d/*.sh`:** racchiude funzionalità specializzate (rete, SSH, gestione cluster, Git, AI locale, gaming, integrazione `forge`, contesto di sistema) così da attivare solo ciò che serve su un determinato host o ruolo.
* **`bootstrap.sh` & `setup-node.sh`:** preparano l'ambiente di lavoro sul nodo e allineano configurazioni e collegamenti.
* **`snapshot.sh` & `verify-reboot.sh`:** aiutano a controllare lo stato prima e dopo un riavvio, riducendo il rischio di regressioni non notate.
* **`tests/posix-smoke.sh`:** verifica rapida della compatibilità POSIX su `sh` / `dash`.

---

## Collegamento con `forge`

`dotfiles` è un repository **autonomo** e non include il codice di `forge`, ma espone variabili d'ambiente, estende il `PATH` e carica moduli (come `env.d/forge.sh`) che vengono utilizzati quando si opera con il repository separato `forge`.

---

## Requisiti e verifiche

* Shell POSIX (`sh`, `dash`) ed eventualmente `zsh` per sessioni interattive.
* Controllo sintattico e smoke test:

```sh
sh -n bootstrap.sh setup-node.sh snapshot.sh verify-reboot.sh env.posix env.nodes profile env.d/*.sh tests/posix-smoke.sh
command -v dash >/dev/null 2>&1 && dash -n env.posix env.nodes env.d/*.sh tests/posix-smoke.sh
./tests/posix-smoke.sh
```

---

## Configurazione locale e sicurezza

* Mantieni impostazioni specifiche della macchina, override locali o parametri non destinati alla condivisione in file ignorati da Git (come `.env.local` o `.env.nodes`).
* Evita di versionare credenziali, chiavi private, file `.un~` / `.DS_Store` o artefatti temporanei.

---

## Manutenzione e buone pratiche

* Verifica con `sh -n` e `dash -n` ogni modifica a `env.posix` o ai moduli in `env.d/` per prevenire bug legati a word splitting, variabili non quotate o costrutti shell-specifici.
* Controlla `git status --short` e `git diff` prima di ogni commit per mantenere il repository pulito e riutilizzabile su nuovi nodi.

### Verifica rapida

* Controlla con `git status --short` in `~/dotfiles` che `README.md` sia posizionato alla radice del repository e che i nomi dei moduli/script coincidano esattamente con quelli presenti nella tua directory `env.d/` e nella root.
