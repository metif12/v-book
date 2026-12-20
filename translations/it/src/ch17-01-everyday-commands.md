# Comandi di ogni giorno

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

## v vet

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

## v test

Esegue i file `_test.v` di una directory o di un file:

```bash
v test .
v test mymodule/mymodule_test.v
```

Le funzioni `test_` vengono chiamate automaticamente, e `assert` al loro interno registra
il fallimento con la sua posizione.

### Eseguire un test specifico

`-run-only` accetta un pattern glob, e girano solo le funzioni `test_` che
corrispondono. Un file senza funzione corrispondente viene saltato:

```bash
v test . -run-only test_parse*
v test . -run-only test_foo,test_bar
```

I glob supportano `*` e `?` - non sono espressioni regolari. Un errore di battitura nel
pattern non corrisponde a nulla, e V riporta comunque successo, quindi controlla il totale.

### Altre opzioni di test

```bash
v -stats test .             # per-test timing and assertion counts
VTEST_ONLY=strings v test . # only test files whose path contains "strings"
```

#### Restare al passo: v up e v clean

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

## v doc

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
## Leggere il codice attraverso il compilatore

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

## Igiene del progetto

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

## Incorporare file

`v bin2v` trasforma file arbitrari in costanti V, così un programma può portarsi
immagini e font invece di leggerli dal disco:

```bash
v bin2v -m main -w assets.v logo.png font.ttf
```

Il file generato contiene `logo_png` e `logo_png_len` (costanti private, quindi
generalo nel modulo che le usa). Senza `-w` il sorgente va su stdout. Per un solo
file, `$embed_file('logo.png')` fa lo stesso a tempo di compilazione.

## Controllare una build

`-check` è un flag di build: scansiona, parsa e controlla ogni funzione senza
produrre un binario.

```bash
v -check .          # the whole project
v -check main.v     # one file
```

È la risposta rapida a "compila ancora?", ed è ciò che un editor
esegue al salvataggio. Non intercetta gli errori che appaiono solo durante la compilazione C o
il linking - per quello serve una build vera.

## Cross-compilazione

V può compilare codice per altri sistemi operativi e architetture da una sola
macchina:

```bash
v -os windows main.v
v -os linux main.v
v -os macos main.v
v -os linux -arch amd64 main.v
v -os linux -arch arm64 main.v
```

[Cross-Compilation and Deployment](ch18-cross-compilation-and-deployment.md)
copre le build di produzione e la pipeline di release.

