# Sea Monkeys

**Closed-system quantum-sampled rule** — un circuito quantistico come generatore di ipotesi,
un automa cellulare chiuso come giudice.

Il nome è la metafora: le bustine di uova che "basta aggiungere acqua". Il circuito è la
bustina (il *prior*), ogni misura è un uovo, il DNA dell'uovo diventa un piccolo programma
macchina, e l'acquario decide se la creatura vive. La **fertilità** di un prior è la frazione
di uova che danno creature vive.

**Autore:** Nicola De Blasio · **Contatto:** [email] · **Licenza:** Apache-2.0

---

## La pipeline in quattro stadi

| Stadio | Cosa succede | Disciplina |
|---|---|---|
| 1. Campionamento | un circuito OpenQASM 3 a 16 qubit viene eseguito N volte (statevector o QPU) | fisica quantistica |
| 2. Mapping | ogni bitstring diventa un'istruzione Thumb-16; 8 istruzioni = 1 kernel da 18 byte | semantica / ISA |
| 3. Evoluzione | il kernel è la legge locale di un reticolo 1D di 32 celle, per 2000 passi | dinamica |
| 4. Giudizio | quattro osservabili classificano il kernel; conteggio e confronto | statistica |

Categorie: **VIVO** (dinamica autonoma), **morto** (sistema saturo), **costante** (legge nulla),
**termico** (legge rumorosa ma dinamica piatta), **piatto** (gradiente basso).

---

## Quickstart

```bash
python3 -m venv .venv && source .venv/bin/activate
pip install qiskit qiskit-ibm-runtime numpy scipy matplotlib

# una run ideale (nessun token, nessun QPU) + report completo
python3 qasm_to_thumb.py --qasm circuits/00_rheo_seed.qasm --source ideal --shots 1024 --seed 2026
python3 report_generator.py
```

Output in `reports/`: `00_SUMMARY.csv`, `00_RUNS.csv`, tre PNG, e i confronti ideale/IBM
se esistono coppie per lo stesso circuito.

**Solo stdlib, senza qiskit** (simulatore interno, due prior di riferimento):

```bash
python3 prior_testbench.py --circuit both --nq 16 --shots 256
```

**Su QPU reale:**

```bash
export QISKIT_IBM_TOKEN=...        # oppure account salvato
python3 qasm_to_thumb.py --qasm circuits/05_ghz_blocks.qasm --source ibm --shots 4096
```

Il seed non viene registrato per le run hardware: il campionamento su QPU non è seedabile.

---

## Layout

```
<seed>/
  circuits/                       sorgenti OpenQASM 3 (i prior)
  runs/<timestamp>/               una run = un RO-Crate 1.1
    ro-crate-metadata.json
    counts.json                   bitstring grezzi
    circuits/<stem>_explicit.qasm
    kernels/kernel_<sha8>.bin
  reports/                        CSV, PNG, JSON, cache
  baseline/                       output di prior_testbench (NON è una run)
  *.py
```

Più directory `<seed>/` = campagne indipendenti. **Non mescolare run con shot count diversi
nello stesso aggregato**: a parità di seed, una run da 4096 shot *contiene* quella da 1024
(il flusso RNG è un prefisso), quindi non sono campioni indipendenti.

---

## Gli script

| Script | Ruolo |
|---|---|
| `qasm_to_thumb.py` | runner e **fonte unica** di mapping, validazione e dinamica (`score_kernel`) |
| `provenance.py` | costruzione RO-Crate 1.1, SHA256, `new_run_id()` con microsecondi |
| `paths.py` | layout del progetto, `ensure()`, `guard_not_cwd()` |
| `rescore.py` | rigiudica kernel esistenti; analisi statica, cache SHA, parallelo, audit |
| `report_generator.py` | aggregato per circuito: CSV + grafici + confronto automatico |
| `analyze_distributions.py` | TVD, Hellinger, Wasserstein esatta, peso di Hamming, 4 pannelli |
| `compare_runs.py` | triage: overlap SHA dei kernel, entropia, frequenza per bit/qubit |
| `prior_testbench.py` | banco con simulatore statevector stdlib (product / entangled) |
| `check_static.py` | verifica il predittore statico contro lo scoring reale |

Regola: mapping e dinamica si importano da `qasm_to_thumb.py`, non si ricopiano.

---

## Invarianti

- **Identità = SHA256 del contenuto.** I nomi sono decorativi; il report aggancia le run per SHA.
- **`bit_convention = msb_first`.** La stringa è il binario standard dell'indice di stato:
  `int(bs, 2)`, con qubit 0 = bit meno significativo (Qiskit little-endian).
- **Scoring deterministico:** `steps=2000, window=500, lattice=32, seed=2026`.
  Stessi byte → stesso punteggio, verificato su esecuzioni indipendenti.
- **Whitelist:** solo `ADDS/SUBS/LSRS/EORS` su R0-R3, chiusura `BX LR`. Nessuna memoria,
  nessun salto, nessun SP. `LSRS #0` rifiutato.
- **Mapping v1 usa i bit 4..15:** servono almeno 16 qubit, altrimenti i bit alti sono zero
  e i kernel degenerano (un circuito a 2 qubit collassa a un solo kernel unico).
- **Dedup dei kernel per SHA**, con `sample_count` e `sample_indices` nel crate.

### Run legacy

Le run precedenti al fix dichiarano `bit_convention: lsb_first`, che è **sbagliato**:
i dati sono sempre stati msb_first. Per confrontarle senza rigenerarle:

```bash
python3 analyze_distributions.py --ideal runs/<legacy> --ibm runs/<nuova> \
        --bit-convention msb_first
```

Mai mischiare legacy e nuove in `auto`: il reversal applicato a una sola delle due run
corrompe anche TVD e Hellinger.

---

## Risultati verificati

### Fertilità per prior (campagna appaiata, 1024 shot, 128 kernel per run)

| circuito | ideale | IBM `ibm_fez` | delta |
|---|---:|---:|---:|
| 00_rheo_seed | 45.3% | 54.7% | +9.4 pp |
| 01_product_uniform | 53.9% | 58.6% | +4.7 pp |
| 02_product_biased_eors | 87.5% | 89.1% | +1.6 pp |
| 03_entangled_chain | 56.3% | 57.8% | +1.6 pp |
| 04_brickwall_ising | 39.1% | 41.4% | +2.3 pp |
| 05_ghz_blocks | 26.6% | 32.8% | +6.2 pp |

Direzione coerente su 6 circuiti su 6 (test dei segni: p = 0.0156 a una coda, 0.031 a due code).

### Predittore statico sound

Deduce la morte di un kernel dal solo testo, senza simularlo. Due domini: propagazione di
costanti esatte e analisi di intervalli (input in [0,255]).

| dataset | kernel | pred. base | pred. estese | falsi positivi | recall costanti |
|---|---:|---:|---:|---:|---:|
| campagna appaiata | 1536 | 268 | 299 | **0** | 230/237 = 97.0% |
| + secondo seed ideale | 2304 | 391 | 432 | **0** | 308/325 = 94.8% |

Nessun kernel VIVO viene mai predetto morto: il filtro non altera la fertilità.
Copertura ~19% dei kernel (53% sul prior GHZ), costo ~1 µs contro ~128 ms della simulazione.

**Meccanismo dimostrato.** La correlazione GHZ porta `rd == rn` nei campi dell'istruzione,
quindi `EORS rX,rX` azzera il registro. Se il byte basso di r0 è 0 la legge è nulla
(cammino senza deriva → `costante`); se è diverso da 0 la deriva satura il reticolo → `morto`.
Recall del predittore sul prior GHZ: **100%**.

### Rumore hardware

- **Peso di Hamming** (numero medio di bit a 1) più basso su QPU in 6 circuiti su 6:
  bias per qubit da −0.7% a −2.2%. Firma del rilassamento verso |0⟩.
- **Struttura statica dei programmi** quasi invariata: 149 kernel staticamente determinati
  su 768 (ideale) contro 150 su 768 (IBM).
- **Eccesso di `EORS rX,rX`** rispetto al null a bit indipendenti: GHZ 3.5–3.7×,
  controlli (uniforme, prodotto biased) ~1.0×.

---

## Cosa NON è dimostrato

- **Nessun vantaggio quantistico.** I circuiti sono a 16 qubit e simulabili classicamente.
  Il prior quantistico è un generatore tra gli altri, non una fonte di superiorità.
- **L'ampiezza dell'effetto sulla fertilità è entro la variabilità run-to-run.** Sul prior GHZ,
  due run ideali con seed diversi hanno dato 52 e 29 kernel costanti. La direzione è coerente,
  la dimensione dell'effetto non è stabilita: servono repliche.
- **Le metriche full-distribution sono sottodimensionate a 1024 shot.** Un esperimento nullo
  (due campionamenti ideali indipendenti) produce TVD e Hellinger uguali o peggiori del
  confronto ideale/QPU. Con 1024 misure su 65536 stati quelle metriche non hanno potere
  discriminante. Usare marginali: peso di Hamming, P(1) per qubit, correlatori.
- **Le soglie delle classi sono euristiche** (`sat > 0.9`, `kstd < 1`, `grad < 3`).
  I predicati esatti (f costante, r0 provabilmente zero) sono la base affidabile.
- Un solo backend (`ibm_fez`), nessuna mitigazione d'errore implementata.
- Ricercatore indipendente, senza affiliazione istituzionale.

---

## Riproducibilità

Ogni run è un RO-Crate 1.1 con SHA256 di circuito, counts e kernel; seed, shots,
`bit_convention`, `kernel_len` e `job_id` dichiarati nel manifest.

```bash
# inventario delle run
python3 - <<'PY'
import json, glob
from pathlib import Path
for run in sorted(glob.glob("runs/*/")):
    f = Path(run)/"ro-crate-metadata.json"
    if not f.is_file(): continue
    p = {}
    for e in json.loads(f.read_text()).get("@graph", []):
        if e.get("@id") == "#sampling":
            p = {x["name"]: x["value"] for x in e.get("additionalProperty", [])}
    print(Path(run).name, p.get("circuit_name"), p.get("source_kind"),
          p.get("shots"), p.get("seed", "-"), p.get("job_id", "-"))
PY

# ri-verifica del predittore statico
python3 check_static.py --jobs 8

# scoring completo, con filtro statico e cache
python3 rescore.py runs/*/kernels/ --quiet --cache --jobs 8

# audit del filtro: simula tutto e confronta con la predizione
python3 rescore.py runs/*/kernels/ --audit-static --quiet
```

La cache conserva **solo la categoria** (la parte costosa). La predizione statica si
ricalcola sempre: cambiare il predittore non richiede di invalidare le simulazioni.

---

## Contesto

I pezzi di questo progetto appartengono a campi consolidati:

- **Quantum Circuit Born Machines** — il circuito come modello generativo
  (Liu & Wang, *Phys. Rev. A* 98, 062324, 2018). Qui i prior sono scritti a mano, non addestrati.
- **Evolving Cellular Automata** — ricerca di regole CA capaci di computazione
  (Mitchell, Hraber, Crutchfield, *Complex Systems* 7, 1993).
- **Interpretazione astratta** — i due domini del predittore statico
  (Cousot & Cousot, POPL 1977).

Nota: questo progetto **non** è "quantum cellular automata" (che quantizza l'automa).
Qui un circuito quantistico *sceglie una regola classica*.

---

## TODO

- [ ] `reproduce.sh` / target `make reproduce`: oggi la riproduzione è due comandi, non uno.
- [ ] Versione inglese del README.
- [ ] Pre-registrazione del protocollo (OSF) prima della prossima campagna.
- [ ] Repliche con seed diversi per stabilire l'ampiezza dell'effetto sulla fertilità.
- [ ] Mapping parametrico a 9 bit per istruzione, per circuiti oltre 30 qubit.
