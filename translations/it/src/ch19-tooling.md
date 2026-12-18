# Capitolo 19: Tooling

Il comando `v` è una toolchain, non solo un compilatore. Questo capitolo copre i
comandi a cui ricorrerai davvero, cosa fa ognuno, e cosa stampa.

## Le basi

### v fmt

Formatta il codice sorgente V. `v fmt` scrive il sorgente formattato su standard output,
quindi `-w` è ciò che cambia il file:

```bash
v fmt -w .                  # every V file here and below
v fmt -w main.v             # one file
cat main.v | v fmt          # from stdin, to stdout
v fmt -diff main.v          # show what would change
v fmt -l .                  # list the files that need formatting
v fmt -verify .             # check without writing: the CI form
```

`-verify` e `-c` controllano entrambi, `-c` è il più rapido dei due e `-verify`
il più preciso. `-w` è ciò che vuoi al salvataggio. Per lasciare un blocco di codice
esattamente com'è scritto, avvolgilo in `// vfmt off` e `// vfmt on`.

Per impostazione predefinita `v fmt` migra anche il modulo `json` rimosso a `json2`; passa
`-no-migrate-json2` per lasciare le importazioni in pace.

### v vet

Riporta costrutti di codice sospetti. Riguarda correttezza e forma, non la
compilazione, quindi eseguilo prima di `v test`:

```bash
v vet .                     # report on the whole project
v vet -W .                  # exit 1 even for warnings: use it in CI
v vet -F .                  # also flag empty and very long functions
v vet -I .                  # suggest functions that could be inlined
v vet -r .                  # find repeated pieces of code
```

Segnala anche scivoloni di stile come l'indentazione a spazi, il che lo rende un paio
d'occhi in più economico su un file che non è ancora passato da `v fmt`.

### v test

Esegue i file `_test.v` di una directory o di un file:

```bash
v test .
v test mymodule/mymodule_test.v
```

Le funzioni `test_` vengono chiamate automaticamente, e `assert` al loro interno registra
il fallimento con la sua posizione.

#### Eseguire un test specifico

`-run-only` accetta un pattern glob, e girano solo le funzioni `test_` che
corrispondono. Un file senza funzione corrispondente viene saltato:

```bash
v test . -run-only test_parse*
v test . -run-only test_foo,test_bar
```

I glob supportano `*` e `?` - non sono espressioni regolari. Un errore di battitura nel
pattern non corrisponde a nulla, e V riporta comunque successo, quindi controlla il totale.

#### Altre opzioni di test

```bash
v -stats test .             # per-test timing and assertion counts
VTEST_ONLY=strings v test . # only test files whose path contains "strings"
```

### v doc

Genera la documentazione di un modulo dai suoi commenti di documentazione. Un modulo
si nomina invece di puntarlo:

```bash
v doc strings
v doc os File
v doc -o docs/ strings
v doc -f markdown -o stdout strings
```

`v vlib-docs` rende la documentazione di ogni modulo della libreria standard in
una volta. `-all` include le dichiarazioni private, `-os cross` documenta i simboli di ogni
piattaforma, e `-check-examples` compila gli esempi nei commenti di documentazione
senza eseguirli.

## Approfondimento

### Leggere il codice attraverso il compilatore

Tre comandi rispondono a domande su un codebase senza leggere ogni file:

```bash
v ast -p site/main.v        # the AST of one file as JSON
v where fn main -mod main   # where a symbol is declared
v mod why veb               # which import chain pulls in a module
```

`v ast` senza `-p` scrive `site/main.json` invece di stampare. `v where`
prende un genere (`fn`, `struct`, `method`, `enum`, `const`, ...) e un nome, e
cerca anche in vlib a meno che `-mod main` non lo limiti al progetto. `v mod why`
stampa un modulo per riga, dal progetto giù fino a quello che hai chiesto; per
un modulo che nulla importa lo dice, che è il caso su cui vale la pena agire.

### Copertura

La copertura è un processo in due passi: compila con `-coverage`, esegui, poi leggi i
contatori.

```bash
v -coverage vcov/ test .    # record what the run entered
v cover vcov/               # a report per file
v cover vcov/ -H            # the hottest lines
v cover vcov/ --uncovered   # functions no run entered
v cover vcov/ --lcov out.info   # the format CI tools read
```

Elimina la directory di copertura tra un'esecuzione e l'altra: i contatori vengono
accodati, quindi una vecchia riporta copertura che non esiste più. A volte serve
`-no-skip-unused` perché le funzioni raggiungibili solo via reflection vengano compilate
e contate.

### Ridurre un errore del compilatore

`v reduce` minimizza un programma che fallisce al più piccolo sorgente che
riproduce ancora l'errore:

```bash
v reduce -m 'unknown function' bad.v
```

Senza `-m`, cerca solo un errore di compilazione C, quindi un errore di un checker ha bisogno
che gli si passi il suo testo. Il risultato finisce in `rpdc_<file>.v` nella cartella
corrente. Abbinallo a `v bug`, che apre una issue precompilata su GitHub, così il report
porta un reproducer minimo invece del file che stavi modificando per caso.

### Igiene del progetto

```bash
v missdoc src/             # public functions with no documentation comment
v missdoc -p src/          # include private functions
v check-md README.md       # are the ```v blocks in this markdown correct?
v bump --patch             # bump the version in v.mod (--minor, --major)
v git-fmt-hook status      # is the pre-commit format hook installed?
v git-fmt-hook install     # install it
```

`v missdoc --verify` esce con codice non zero quando manca documentazione, che è la
forma per la CI. `v check-md` compila gli esempi V in un file markdown - la stessa idea
del `tools/code_check.vsh` di questo libro - e riporta i blocchi rotti
o non formattati. `v bump` trova la prima riga che sembra una versione in `v.mod` (o nei
file che nomini) e la incrementa.

### Incorporare file

`v bin2v` trasforma file arbitrari in costanti V, così un programma può portarsi
immagini e font invece di leggerli dal disco:

```bash
v bin2v -m main -w assets.v logo.png font.ttf
```

Il file generato contiene `logo_png` e `logo_png_len` (costanti private, quindi
generalo nel modulo che le usa). Senza `-w` il sorgente va su stdout. Per un solo
file, `$embed_file('logo.png')` fa lo stesso a tempo di compilazione.

### Cronometrare e ripetere

```bash
v time CMD              # how long CMD took, and its exit code
v repeat -r 5 "v version"   # repeat and collect statistics
v retry CMD             # rerun until it succeeds (10 retries, 15 minutes)
```

`v time` è la risposta quando ti chiedi quale di due comandi sia davvero
più economico. `v repeat` esegue un comando più volte e riporta media e dispersione,
con `-w` esecuzioni di warmup, `-s` serie e `-m`/`-f` limiti di regressione per la CI.
`v retry` serve per chiamate di rete instabili o una porta occupata; `-r` e `-t` cambiano i suoi
limiti, e `--` prima del comando tiene i suoi flag fuori dal parser di V.

### Parlare con gli agenti di coding: v mcp

V include un server Model Context Protocol (MCP) che espone il compilatore stesso
come strumenti. MCP è il protocollo che parlano gli agenti di coding e gli editor; il server è
il modo in cui un agente fa una domanda a V invece di indovinare.

```bash
v mcp tools                     # list the tools, and exit
v mcp serve                     # serve over stdio: what editors launch
v mcp serve --http 127.0.0.1:8080  # serve over Streamable HTTP instead
v mcp serve --read-only         # register no tool that writes a file
v mcp serve --root src          # resolve relative paths against src
```

Gli strumenti rispondono a domande che solo il compilatore può rispondere: cos'è questo progetto
(`v_project_info`), cosa dichiara un file (`v_symbols`), cosa c'è in una posizione
(`v_symbol_at`), dove viene usato un simbolo (`v_references`), una firma della stdlib
(`v_stdlib_doc`), se il codice passa il type-check (`v_check`), se i test passano
(`v_test_run`), le route di un'app veb (`v_veb_routes`), più
strumenti di formattazione, rinomina e modifica guardata (`v_format`, `v_rename_symbol`, `v_edit_replace`).
Il parser e il formatter girano nel processo, quindi rispondono correttamente su codice
che non compila ancora; `v_check` esegue il compilatore, quindi la sua risposta è quella
che darebbe una build.

Registra il server con un client invece di modificare il suo JSON a mano:

```bash
v mcp install                   # show the entry for every client it finds
v mcp install opencode          # write it into opencode's configuration
v mcp install --project         # the project file instead of the user one
v mcp install claude-code --print  # print it, write nothing
v mcp uninstall opencode        # remove it again
v mcp uninstall --all           # remove it from every client that has it
```

I client che conosce:

| Client | File utente | File di progetto | Chiave |
| --- | --- | --- | --- |
| opencode | `~/.config/opencode/opencode.json` | `opencode.json` | `mcp` |
| Claude Code | `~/.claude.json` | `.mcp.json` | `mcpServers` |
| Cursor | `~/.cursor/mcp.json` | `.cursor/mcp.json` | `mcpServers` |
| VS Code | `<config>/Code/User/mcp.json` | `.vscode/mcp.json` | `servers` |
| Zed | `settings.json` di Zed | - | `context_servers` |
| Gemini CLI | `~/.gemini/settings.json` | `.gemini/settings.json` | `mcpServers` |

Una voce opencode, come la scrive `v mcp install`, appare così:

```json
{
  "mcp": {
    "v": {
      "command": ["C:\\Users\\you\\v\\v.exe", "mcp", "serve"],
      "type": "local",
      "enabled": true
    }
  }
}
```

Gli altri client prendono una stringa `command` più un array `args` invece di un unico
array `command`. La voce nomina il compilatore che ha eseguito l'installer, con il suo
percorso completo, così continua a funzionare quando `PATH` cambia. L'installer modifica il file
testualmente: i commenti attorno alla voce sopravvivono, le altre impostazioni restano intatte, e
un JSON invalido viene segnalato invece che riscritto. Non scrive nessun token o
credenziale - non c'è nulla da autenticare.

Un ciclo utile una volta che il server è connesso:

1. `v_project_info` una volta, per conoscere il modulo, il compilatore e la root.
2. `v_symbols` prima di leggere un file; porta i commenti di documentazione.
3. `v_check` dopo ogni modifica; restituisce file, riga e colonna.
4. `v_test_run` per il comportamento - `v_check` non può intercettare un risultato sbagliato.

Il server pubblica anche risorse: ogni testo di help installato è leggibile come
`v://help/<topic>`, e le skill incluse sono leggibili come
`skill://<name>/<path>`.

### Agent skill: v skills

Il compilatore porta anche agent skill - brevi insiemi di istruzioni che un agente
carica quando un compito li richiede. Una skill è una directory con un punto d'ingresso `SKILL.md`,
il layout che gli agenti di coding leggono già.

```bash
v skills list                 # the bundled catalogue and what is installed
v skills add v-lang           # install one into this project
v skills add v-tools --global # install one for the current user
v skills update               # refresh stale project skills
v skills update --global      # refresh stale global skills
v skills path v-lang          # where is it installed?
v skills remove v-lang        # uninstall one
```

Le skill di progetto vivono in `.agents/skills/<name>/` e quelle globali in
`~/.agents/skills/<name>/`. Installa solo ciò che serve al lavoro: un agente può portare
i nomi e le descrizioni nel suo contesto e caricare la skill completa su richiesta.
L'installazione registra ciò che ha scritto in `origin.json` accanto alle directory
delle skill, ed è così che `update` distingue una vecchia copia invariata (`stale`) da una
modificata localmente (`edited or unrecorded`). `--force` sovrascrive le modifiche locali,
`--dry-run` mostra un'anteprima, e `v up -skills` aggiorna le skill globali mentre
aggiorna V.

### Output del compilatore per gli agenti

Un agente che legge l'output del compilatore vuole struttura, non un estratto del sorgente. Tre
flag lo controllano:

```bash
v -check -json-errors main.v    # one JSON object per diagnostic
v -check -agent-errors main.v   # the same, plus an agent envelope
v -nocolor -check main.v        # no ANSI escapes
```

`-json-errors` stampa ogni errore, avviso e nota come un oggetto JSON per riga
su stderr, con `file`, `line`, `col`, `end_line`, `end_col`, `severity` e
`message`. Righe e colonne partono da 1 e le colonne contano i byte.

`-agent-errors` implica `-json-errors` e aggiunge `error_code` (un codice stabile come
`E_CHECK_UNDEFINED_VAR`), `context_snippet` (la riga di sorgente incriminata),
`explanation`, `suggested_fix`, `doc_url` e `location`. I codici sono
documentati in `SKILL.md` alla radice del repository V. `-ai-diagnostics` e
`-agent-diagnostics` sono accettati come alias. `v mcp` richiede questa forma per
`v_check` e `v_test_run` automaticamente, quindi un agente che usa il server MCP la ottiene
senza passare il flag.

Per un file contenente `x := y + 1` dove `y` non è definito, `-agent-errors`
stampa questo (formattato qui; il compilatore lo stampa su una riga):

```json
{
  "file": "main.v",
  "line": 2,
  "col": 7,
  "end_line": 2,
  "end_col": 8,
  "severity": "error",
  "message": "undefined variable: `y`",
  "error_code": "E_CHECK_UNDEFINED_VAR",
  "context_snippet": "\tx := y + 1",
  "explanation": "V requires every variable to be declared before it is used. An identifier that resolves to no declaration in scope is an error.",
  "suggested_fix": "Declare the variable before use, for example `name := value`, or fix the typo in its name.",
  "doc_url": "https://github.com/vlang/v/blob/master/SKILL.md#E_CHECK_UNDEFINED_VAR",
  "location": { "file": "main.v", "line": 2, "column": 7 }
}
```

`-color` e `-nocolor` forzano l'attivazione o la disattivazione della colorazione ANSI; un file di log o una pipe
vuole `-nocolor`. `-W` trasforma gli avvisi in errori, che è ciò che vuole un job di CI.
Le diagnostiche vanno su stderr, così stdout resta pulito per l'output del programma stesso.

### Controllare una build

`-check` è un flag di build: scansiona, parsa e controlla ogni funzione senza
produrre un binario.

```bash
v -check .          # the whole project
v -check main.v     # one file
```

È la risposta rapida a "compila ancora?", ed è ciò che un editor
esegue al salvataggio. Non intercetta gli errori che appaiono solo durante la compilazione C o
il linking - per quello serve una build vera.

### Cross-compilazione

V può compilare codice per altri sistemi operativi e architetture da una sola
macchina:

```bash
v -os windows main.v
v -os linux main.v
v -os macos main.v
v -os linux -arch amd64 main.v
v -os linux -arch arm64 main.v
```

[Cross-Compilation and Deployment](ch21-cross-compilation-and-deployment.md)
copre le build di produzione e la pipeline di release.

### Profilazione

La profilazione è un flag di build più che un comando. `-profile` strumenta il
programma, scrive un profilo all'uscita, e `-prof` è la grafia più corta:

```bash
v -profile profile.txt run main.v   # write the report to profile.txt
v -prof run main.v                  # print the report to standard output
```

Il report ha cinque colonne: numero di chiamate, tempo totale, tempo esclusivo, tempo
medio, e il nome della funzione. La colonna del tempo esclusivo è quella che mostra dove il
programma passa davvero il tempo, ed è quella su cui ordinare:

```bash
sort -n -k3 profile.txt | tail
```

Compagni utili:

```bash
v -profile-fns println,main -profile run main.v   # only these functions and what they call
v -profile-no-inline -profile profile.txt run main.v   # leave @[inline] out of the report
v -d no_profile_startup -profile - run main.v     # leave module init out of the report
```

Per una misura rapida, un cronometro dentro il programma spesso basta -
[Prestazioni](ch22-performance-and-benchmarking.md) ha il pattern.

### Diagnosticare: v doctor e v env

`v doctor` stampa i dettagli che servono a un bug report: la versione del compilatore, lo
stato di git, l'ambiente, e la toolchain C trovata. Segnala anche una `vlib`
che non appartiene all'eseguibile `v`, o un checkout che non è al commit da cui V
è stato compilato.

```bash
v doctor
```

`v env` stampa le impostazioni che il compilatore usa, una per riga, con il valore
a cui V ricadrebbe quando una variabile non è impostata - `VEXE`, `VROOT`, `VOS`,
`VARCH`, `VMODULES`, `VTMP`. Un solo nome dà solo il suo valore, che è ciò che vuole
una sostituzione di shell, e `-json` li dà tutti come un unico oggetto:

```bash
v env
v env VMODULES
v env -json
```

### Restare al passo: v up e v clean

`v up` aggiorna il compilatore V da GitHub, poi controlla se TinyCC incluso ha
aggiornamenti e pulisce le cache vecchie quando qualcosa è cambiato:

```bash
v up
v up -prod      # build the updated compiler with optimizations
```

Una build lascia il suo eseguibile accanto ai sorgenti, con il loro nome. `v clean`
rimuove esattamente quel nome, e nient'altro:

```bash
v clean .                # remove the binary a `v .` build would write
v clean -n .             # show what it would do
```

Le build sono memorizzate in cache per modulo per impostazione predefinita: i moduli invariati riusano le loro
dichiarazioni parsate e gli oggetti nativi, ed è per questo che la seconda build di un progetto è
molto più veloce. `-nocache` lo disattiva per una singola build, e `v wipe-cache` rimuove
la cache quando sospetti che sia obsoleta. (Il vecchio flag `-usecache` non c'è più:
la cache è semplicemente attiva.)

## Pacchetti e strumenti

I moduli si installano da [VPM](https://vpm.url4e.com) in `~/.vmodules`:

```bash
v install mymodule
v install --local mymodule              # into the project instead
v list                                  # what is installed
v outdated                              # what has an update
v update mymodule                       # update one
v upgrade                               # update everything
v remove mymodule                       # uninstall
v search mymodule                       # search the registry
v show mymodule                         # details of a published module
v mod why mymodule                      # why a module is in the build graph
```

Le dipendenze risolte per un progetto sono registrate in `v.mod.lock`, e
`v install --locked` rifiuta di risolverle diversamente.

`v link` crea un symlink del progetto corrente in `~/.vmodules`, ed è così che
sviluppi un modulo e lo usi nello stesso momento. `v unlink` lo annulla.

`v tool NAME` compila ed esegue un modulo strumento per nome, come lo risolverebbe
un'importazione - nessun percorso da ricordare:

```bash
v tool greet        # run ~/.vmodules/greet, or a checkout beside the project
v tool              # list the tool modules V can see
```

## Errori comuni

| Errore | Cosa succede | Correzione |
|---|---|---|
| Eseguire `v fmt` e aspettarsi che il file cambi | Il sorgente formattato viene stampato | Usa `v fmt -w` |
| Usare `v fmt -c` come unico gate di CI | È più rapido ma meno preciso di `-verify` | Usa `-verify` in CI |
| Un errore di battitura in `-run-only` | Nulla corrisponde, e V riporta successo con 0 test | Controlla il pattern e il totale |
| Aspettarsi che `v -check` intercetti gli errori C | Solo il codice V viene parsato e controllato | Fai anche una build vera |
| `v up` dentro una pipeline CI | Cambia il compilatore sotto la build | Fissa una versione |
| Leggere `v doctor` come opzionale in un bug report | Porta gli avvisi di disallineamento vlib/compilatore | Incollalo intero |
| Eseguire `v watch` in uno script | Continua a girare e riesegue a ogni cambiamento | Eseguilo in un terminale |
| Riusare una directory di copertura | I contatori vengono accodati, quindi il report è vecchio | Eliminala tra un'esecuzione e l'altra |
| Parsare diagnostiche colorate in uno script | Le sequenze ANSI sporcano il testo | `-nocolor`, o `-json-errors` per la struttura |
| Aspettarsi che `v mcp install` richieda un token | La voce nomina il compilatore, nient'altro | Nulla da configurare |

## Riferimento

| Comando | A cosa risponde |
|---|---|
| `v fmt` | Il sorgente è formattato? (`-w`, `-diff`, `-l`, `-verify`, `-c`) |
| `v vet` | Qualcosa sembra sospetto? (`-W`, `-F`, `-I`, `-r`, `-p`) |
| `v test` | I test passano? (`-run-only`, `-stats`, `VTEST_ONLY`) |
| `v doc` | Cosa documenta questo modulo? (`-all`, `-f`, `-o`, `-os cross`) |
| `v ast` | Qual è la forma di questo file? (`-p` per JSON su stdout) |
| `v where` | Dove è dichiarato questo simbolo? (`-mod`, `-dir`, `-vis`) |
| `v mod why` | Cosa importa questo modulo? |
| `v reduce` | Qual è il sorgente più piccolo che fallisce ancora? |
| `v cover` | Cosa ha eseguito la corsa dei test? (`-H`, `--uncovered`, `--lcov`) |
| `v missdoc` | Quali funzioni pubbliche mancano di un commento di documentazione? (`-p`, `--verify`) |
| `v check-md` | I blocchi V in questo Markdown compilano? |
| `v bump` | Sposta avanti la versione in `v.mod` (`--patch`, `--minor`, `--major`) |
| `v bin2v` | Incorpora questi file come costanti V |
| `v time`, `v repeat`, `v retry` | Quanto ci vuole, ed è instabile? |
| `v mcp` | Come parla un agente di coding a questo compilatore? (`serve`, `tools`, `install`) |
| `v skills` | Quali agent skill include questo compilatore? (`list`, `add`, `update`, `remove`, `path`) |
| `v -check` | Il codice V compila ancora? |
| `v -json-errors`, `v -agent-errors` | Uno strumento può leggere le diagnostiche come JSON? (la forma agente implica quella JSON) |
| `v -color`, `v -nocolor` | Le diagnostiche devono mantenere i colori ANSI? |
| `v -profile` | Dove passa il tempo il programma? |
| `v doctor`, `v env` | Cosa sta facendo questa installazione? |
| `v up`, `v clean` | Aggiorna il compilatore, rimuovi residui di build |
| `v install`, `v list`, `v outdated`, `v update`, `v upgrade`, `v remove` | Gestione dei pacchetti |
| `v link`, `v unlink` | Usa un checkout locale come modulo installato |
| `v tool` | Esegue un modulo strumento per nome |

## Esercizi

1. Esegui `v fmt -l .` in un progetto, formatta un file elencato con `-w`, e conferma che sparisce dalla lista.
2. Aggiungi due funzioni `test_`, fanne fallire una, ed esegui solo l'altra con `-run-only`.
3. Compila un piccolo programma con `-profile profile.txt`, poi ordina il report per tempo esclusivo e nomina la funzione più lenta.

## Avanti

[Capitolo 20: Progetto Finale: Applicazione Web](ch20-final-project.md)
