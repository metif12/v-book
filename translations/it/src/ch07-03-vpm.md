# VPM

VPM è il registro dei pacchetti di V, e gli strumenti che ci parlano arrivano con il
compilatore. Non c'è altro da installare: `v install`, `v search`, `v update`
e gli altri sono sottocomandi di `v`. Un pacchetto è solo un modulo, quindi usarne uno
è identico a importare un modulo della libreria standard.

## Le basi

### Installare

```bash
v install PACKAGE
```

Il pacchetto viene scaricato in VMODULES - la cartella globale dei moduli. Esegui
`v env` per vedere esattamente dov'è; su Windows è sotto il profilo utente
(`...\.vmodules`), e la variabile d'ambiente `VMODULES` la sovrascrive.

Dopo l'installazione, importa il modulo per nome:

```v ignore
import mypackage

fn main() {
    println(mypackage.hello())
}
```

Nessun percorso appare nel sorgente. V risolve il nome attraverso il percorso di ricerca
dei moduli: prima la cartella del progetto, poi `vlib`, poi VMODULES.

### Cercare

```bash
v search json
```

`v search` interroga il registro e stampa i pacchetti corrispondenti. Il catalogo
cambia continuamente, quindi cerca prima di installare invece di fidarti di un nome che
ricordi.

### Gestire ciò che è installato

```bash
v list                 # everything installed
v outdated             # installed modules that have newer versions
v show PACKAGE         # details of a package on VPM
v update PACKAGE       # update one
v update               # update all
v upgrade              # upgrade all outdated modules
v remove PACKAGE       # uninstall one
```

`v update` e `v remove` riscrivono anche il `v.mod.lock` del progetto quando vengono
eseguiti dentro un progetto, così il lock file resta coerente con ciò che è installato.

### Dipendenze in v.mod

Un progetto registra ciò che gli serve in `v.mod`:

```v ignore
Module {
    name: 'my_project'
    description: 'My first V project'
    version: '0.1.0'
    license: 'MIT'
    dependencies: []
}
```

Con i pacchetti elencati lì, `v install` senza argomenti li installa tutti:

```bash
v install
```

Una stringa di dipendenza può essere una versione o un intervallo, e il manifest può dire più
di cosa installare:

```v ignore
Module {
    dependencies: ['vsl@^0.1.47', 'nedpals.args@>=0.4.0 <0.6.0']
    dev_dependencies: ['markdown'] // needed by this project, not by its users
    min_v: '0.5.3'                 // refuse to resolve on an older V
}
```

VPM sceglie una release taggata che soddisfa ogni requisito, e torna indietro
verso release più vecchie quando sono in conflitto. `dependency_overrides` nel manifest root
può forzare la versione di un pacchetto in tutto il grafo.

I commit risolti sono registrati in `v.mod.lock`, accanto a `v.mod`. Committa il lock
file quando vuoi che ogni checkout del progetto compili con le stesse
versioni delle dipendenze.

## Approfondimento

### Installazioni locali

`v install --local` mette il pacchetto nella cartella dei moduli del progetto stesso - quella
che contiene `v.mod` - invece che in VMODULES:

```bash
v install --local PACKAGE
```

Questo mantiene un progetto autocontenuto e rende la dipendenza parte del
checkout. `--locked` rifiuta di risolvere una dipendenza diversamente da
`v.mod.lock`, che è ciò che di solito vuole la CI.

I progetti con intervalli hanno aggiornamenti più precisi: `v update -p PACKAGE --precise REF`
seleziona un ref esatto controllando ogni vincolo, e `v update --latest`
allarga i requisiti diretti a intervalli caret per la più recente release stabile risolvibile.
`v install --frozen` usa il lock file senza scriverlo. Per vedere
*perché* una versione è stata scelta, `v why PACKAGE` mostra il vincolo di ogni genitore e
`v mod graph` stampa gli archi delle dipendenze con le loro versioni.

### Collegare un modulo in sviluppo

Un modulo che stai modificando non è installato - è collegato. `v link` crea un symlink del
progetto corrente in VMODULES, usando il campo `name` del suo `v.mod`:

```bash
cd mymodule
v link
# now other projects can `import mymodule`
v unlink
```

È il flusso per sviluppare una libreria e un consumatore nello stesso momento:
modifichi la libreria, esegui il consumatore, vedi subito il cambiamento.

### Perché questo modulo è qui?

Due comandi rispondono a domande simili da fonti diverse:

```bash
v mod why mymodule    # the import chain that brings it into the build
v mod graph           # dependency edges declared in v.mod
v why                 # the v.mod dependency graph
```

`v mod why` legge le effettive istruzioni `import`, quindi spiega la build.
`v why` legge i manifest `v.mod`, non tocca mai la rete, e spiega le
dipendenze dichiarate - incluse quelle che più nulla importa.

### Intervalli di versione e altre fonti

```bash
v install vsl@^0.1.47            # a version range
v install --git https://example.com/foo.git
v install --once PACKAGE        # only if not already installed
```

Gli intervalli selezionano i tag che soddisfano ogni requisito, tornando indietro
tra le release quando serve. Una risoluzione fallita stampa le catene di requisiti prima di
cambiare qualsiasi cosa installata.

### Eseguire strumenti

Un pacchetto può essere un programma invece che una libreria:

```bash
v tool            # list the tool modules that can be seen
v tool greet      # build and run the module named greet
```

`v tool NAME` risolve il nome come farebbe un'importazione, quindi valgono le stesse
regole di ricerca. Compila ed esegue codice dal percorso di ricerca dei moduli - la stessa
fiducia che già riponi in un pacchetto quando lo installi.

## Errori comuni

| Errore | Cosa succede | Correzione |
|---|---|---|
| Importare un modulo non installato | `cannot import module "nosuchmodule" (not found)` | `v install PACKAGE` |
| Modificare file in VMODULES direttamente | Le tue modifiche spariscono al prossimo aggiornamento e non sono nel controllo di versione | Sviluppa in una cartella e collegala con `v link` |
| Dimenticare di elencare una dipendenza in `v.mod` | Un'altra macchina non può riprodurre la build | Aggiungila a `dependencies` e committa `v.mod.lock` |
| Aspettarsi che `v why` legga le importazioni | Legge solo i manifest `v.mod` | Usa `v mod why` |
| Eseguire `v update` dentro un progetto e ignorare il diff del lock | `v.mod.lock` cambia con l'aggiornamento | Rivedi e committa il cambiamento del lock |
| Dare per scontato che un nome di pacchetto sia libero | Il registro cambia; un nome può essere occupato | Prima `v search` |

## Riferimento

| Comando | Scopo |
|---|---|
| `v install PACKAGE` | Installa un pacchetto in VMODULES |
| `v install` | Installa tutto ciò che è in `v.mod` |
| `v install --local PACKAGE` | Installa nella cartella del progetto |
| `v search TERM` | Cerca su VPM |
| `v list` | Elenca i pacchetti installati |
| `v outdated` | Elenca i pacchetti con aggiornamenti |
| `v show PACKAGE` | Mostra i dettagli di un pacchetto |
| `v update [PACKAGE]` | Aggiorna uno o tutti |
| `v upgrade` | Aggiorna tutti i moduli obsoleti |
| `v remove [PACKAGE]` | Rimuove uno o tutti |
| `v link` / `v unlink` | Aggiunge / rimuove il progetto corrente in VMODULES |
| `v mod why MODULE` | Mostra la catena di importazioni di un modulo |
| `v why` | Mostra il grafo delle dipendenze di `v.mod` |
| `v tool [NAME]` | Elenca o esegue i moduli strumento |
| `v env` | Stampa VMODULES, VROOT e i percorsi correlati |

## Esercizi

1. Esegui `v search` per un argomento che ti interessa, installa un pacchetto e importalo
   in un progetto usa e getta.
2. Aggiungi una dipendenza a `v.mod`, poi esegui `v install` nudo e controlla che
   appaia `v.mod.lock`.
3. Crea un piccolo modulo, collegalo a VMODULES con `v link`, usalo da un secondo
   progetto, poi `v unlink` e osserva l'importazione fallire.

## Avanti

[Capitolo 8: Collezioni](ch08-collections.md)
