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
