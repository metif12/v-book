# Struttura del Progetto

Un progetto V è una directory. V compila i file `.v` al suo interno, trova i moduli nelle sottodirectory, e legge un `v.mod` alla radice quando deve conoscere il nome e le dipendenze del progetto.

## Il progetto più piccolo

```
my_project/
├── v.mod
└── main.v
```

```v
module main

fn main() {
    println('Hello World!')
}
```
```output
Hello World!
```

`module main` dichiara questo file parte del modulo eseguibile; `fn main()` è il punto di ingresso. Da dentro la cartella, `v run .` lo compila ed esegue.

## I moduli sono directory

Una sottodirectory è un modulo, e `module <name>` deve corrispondere al nome della directory:

```
my_project/
├── main.v
├── math/
│   └── vector.v     // module math
└── text/
    └── wrap.v       // module text
```

```v ignore
import math

fn main() {
    println(math.add(2, 3))
}
```

La libreria standard di V segue la stessa regola: `vlib/os/` è `module os`. Il percorso di ricerca dei moduli è prima la cartella del progetto, poi `vlib`, poi le cartelle globali dei moduli - ecco perché un modulo locale ombreggia un pacchetto installato con lo stesso nome.

## v.mod

Il manifest alla radice. È opzionale per un singolo file, e utile per qualsiasi cosa pubblicata o che dipenda da pacchetti - vedi [v.mod](ch02-02-vmod.md).

## I test stanno accanto al codice

Un file che termina in `_test.v` appartiene allo stesso modulo ed è eseguito da `v test .`:

```
my_project/
├── math/
│   ├── vector.v
│   └── vector_test.v
```

## Creare un progetto

```bash
v init
```

`v init` crea lo scheletro di un progetto nella directory corrente (fa qualche domanda): un `main.v` con Hello World, un `v.mod` con il nome della cartella, e un `.gitignore`. `v new my_project` fa lo stesso in una nuova cartella. Aggiungi `--agents-md` se vuoi anche un `AGENTS.md` per gli agenti di coding AI.

## Un esempio reale: questo libro

```
v-book/
├── v.mod                # the project manifest
├── src/                 # the book's Markdown pages
├── site/                # the site generator (V)
├── tools/               # CI gates (V scripts)
├── static/              # CSS, JS, images
└── translations/        # 16 translated editions
```

`v run site` esegue il generatore in `site/`, che è una cartella con `main.v` come qualsiasi altro progetto eseguibile.

## Approfondimento

- `v run <dir>` esegue il `main.v` di una directory - `v run .` per quella corrente.
- Solo i file nella stessa directory condividono un modulo; le importazioni attraversano le directory.
- Il codice specifico per piattaforma vive nei file `*_windows.v`, `*_linux.v` - V sceglie quelli giusti automaticamente.
- Gli script con estensione `.vsh` sono strumenti eseguibili, non moduli di progetto - è così che funziona `tools/code_check.vsh`.

## Errori comuni

| Errore | Cosa succede | Correzione |
|---|---|---|
| `module foo` in una directory chiamata `bar` | L'importazione non risolve a nulla | Rinomina la directory o il modulo |
| Due funzioni `main` in un modulo | Errore di compilazione | Un punto di ingresso per programma |
| Eseguire `v run` dentro una sottodirectory | Compila solo quella cartella e fallisce se non ha un punto di ingresso | Esegui dalla radice del progetto |

## Esercizi

1. Crea un progetto con `v init`, aggiungi un modulo `greet/` e importalo da `main.v`.
2. Esegui `v run .` dalla radice, poi da dentro `greet/`, e confronta.
3. Dove cerca i test `v test .`?

## Avanti

[v.mod](ch02-02-vmod.md)
