# Sistema di Moduli

Un programma V è un insieme di moduli. Un modulo è una directory di file `.v` che
condividono un namespace: ogni dichiarazione in quella directory vede ogni altra,
indipendentemente dal file in cui vive. Le importazioni collegano i moduli, e il nome del modulo
è ciò che scrivi prima del punto.

Questo design è il motivo per cui un progetto V resta leggibile mentre cresce. Dividi il codice in
cartelle per responsabilità, ogni cartella ottiene un namespace, e un file può solo
raggiungere un'altra cartella attraverso un `import` esplicito.

## Le basi

### Un programma è un modulo

Ogni file `.v` appartiene a un modulo. Il punto di ingresso è `fn main()` nel
modulo `main`, e un file senza dichiarazione di modulo fa parte di `main`:

```v
fn main() {
    println('hello from module main')
}
```
```output
hello from module main
```

Scrivere la dichiarazione per esteso è permesso, ed è utile quando un file non è
ovviamente il punto di ingresso:

```v
module main

fn main() {
    println('explicit module main')
}
```
```output
explicit module main
```

### Importare un modulo

`import` porta un altro modulo nel file. Poi chiami le sue dichiarazioni
pubbliche attraverso il nome del modulo:

```v
import math

fn main() {
    println(math.sqrt(16))
    println(math.max(2, 7))
}
```
```output
4.0
7
```

Un'importazione è per file, non per progetto. Un altro file nello stesso modulo deve
scrivere il proprio `import` se vuole usare anche `math`.

### Il tuo modulo

Un modulo è semplicemente una directory accanto al tuo codice:

```
my_project/
├── v.mod
├── main.v
└── calc/
    ├── calc.v
    └── extra.v
```

`calc/calc.v` dichiara il modulo e marca ciò che l'esterno può usare con
`pub`:

```v ignore
module calc

pub const version = '1.0'

pub fn add(a int, b int) int {
    return a + b
}

fn secret() int {
    return 42
}
```

`calc/extra.v` è un secondo file nello stesso modulo. Condivide il namespace, quindi
chiama `add` e `secret` senza importare nulla:

```v ignore
module calc

pub fn double(x int) int {
    return add(x, x)
}

pub fn answer() int {
    return secret()
}
```

`main.v` importa la directory con il nome del suo modulo:

```v ignore
import calc

fn main() {
    println(calc.add(2, 3))
    println(calc.double(4))
    println(calc.answer())
    println(calc.version)
}
```

### Eseguire un progetto

Ci sono due comandi diversi, e la differenza conta:

```bash
v run .          # compile every .v file in the main module directory
v run main.v     # compile just this file
```

`v run .` è il comando del progetto. Se `main.v` chiama un helper che vive in
`util.v`, solo `v run .` lo vede; `v run main.v` riporta `unknown function:
helper`. Usa `v run .` mentre sviluppi un programma su più file.

### Importazioni selettive e alias

Un'importazione completa non è l'unica forma. Le graffe portano nomi specifici nello
scope, e `as` rinomina il modulo:

```v
import math as m

fn main() {
    println(m.abs(-3))
}
```
```output
3
```

```v
import math { max, min }

fn main() {
    println(max(2, 7))
    println(min(2, 7))
}
```
```output
7
2
```

Un'importazione selettiva è comunque un'importazione di modulo - il compilatore controlla che ogni
nome che elenchi esista e sia pubblico.

### Sottomoduli

Una directory dentro la directory di un modulo è un sottomodulo. Il suo nome di modulo è il
nome della propria directory, e il percorso di importazione li unisce con un punto:

```
shapes/
├── shapes.v          module shapes
└── circle/
    └── circle.v      module circle
```

```v ignore
// shapes/circle/circle.v
module circle

import math

pub fn area(r f64) f64 {
    return math.pi * r * r
}

pub fn name() string {
    return 'circle'
}
```

```v ignore
// main.v
import shapes.circle

fn main() {
    println(circle.area(2))
    println(circle.name())
}
```

Il percorso di importazione è `shapes.circle`, ma il nome che chiami è l'ultimo segmento:
`circle.area`, non `shapes.circle.area`.

### v.mod

`v.mod` marca la radice di un progetto e lo descrive:

```v ignore
Module {
    name: 'my_project'
    description: 'My first V project'
    version: '0.1.0'
    license: 'MIT'
    dependencies: []
}
```

Una build semplice non lo richiede - `v run .` compila una cartella senza -
ma VPM, `v link` e la risoluzione delle dipendenze lo leggono, quindi ogni progetto che sarà
condiviso o installato dovrebbe averlo. La lista `dependencies` è ciò che
`v install` senza argomenti installa.

### Inizializzazione di un modulo

Un modulo può dichiarare `fn init()`. Viene eseguita una volta quando il modulo è importato,
prima di `main`:

```v ignore
// db/db.v
module db

fn init() {
    println('db ready')
}

pub fn connect() string {
    return 'connected'
}
```

Tieni `init` piccolo. Gira come effetto collaterale di un'importazione, il che lo rende un posto
povero per lavoro che il chiamante potrebbe non aspettarsi.

## Approfondimento

- **Un namespace per modulo.** Tutti i file in una directory lo condividono. L'ordine dei file
  non conta, e un helper privato in `calc.v` è chiamabile da
  `extra.v`.
- **Il nome del modulo deve corrispondere al nome della directory.** Una directory `calc` il cui
  file dice `module maths` fallisce con `bad module definition: main.v imports
  module "calc" but calc/calc.v is defined as module 'maths'`.
- **Il percorso di ricerca** è la cartella del progetto, `vlib` (la libreria standard), e
  le cartelle globali dei moduli (VMODULES). Ecco perché `import math` trova la
  libreria standard mentre `import calc` trova la tua cartella.
- **Costanti di posizione a tempo di compilazione.** `@MOD` è il nome del modulo corrente e
  `@FILE` il percorso del file corrente:

  ```v
  fn main() {
      println(@MOD)
  }
  ```
```output
main
```

  In un modulo di libreria `@MOD` stampa il nome di quel modulo; in un programma stampa
  `main`.
- **La documentazione segue la visibilità.** `v doc calc` stampa l'API
  pubblica del modulo - costanti, funzioni, tipi e metodi che sono `pub` - il che
  lo rende un modo rapido di rivedere cosa un modulo espone davvero.
- **Non riusare un nome della libreria standard.** Un modulo locale chiamato `math`
  collide con `vlib/math` a livello C (`conflicting types for 'math__abs'`).
  Scegli un nome specifico del progetto.

## Errori comuni

| Errore | Cosa succede | Correzione |
|---|---|---|
| `module maths` in una directory chiamata `calc` | `bad module definition: main.v imports module "calc" but calc/calc.v is defined as module 'maths'` | Fai in modo che il nome del modulo sia uguale al nome della directory |
| `v run main.v` mentre un helper vive in `util.v` | `unknown function: helper` | Usa `v run .` |
| Importare un modulo e non usarlo mai | Avviso: `module 'os' is imported but never used` | Rimuovi l'importazione, o scrivi `import os as _` |
| Chiamare un modulo come uno della libreria standard | Un conflitto di tipi a livello C in fase di build | Scegli un nome di modulo unico |
| Chiamare `shapes.circle.area()` per `import shapes.circle` | `unknown function` su `shapes` | Chiama `circle.area()` |
| Dimenticare `pub` sulla funzione che importi | `function ... is private` | Marca la dichiarazione `pub` |

## Riferimento

| Forma | Significato |
|---|---|
| `module name` | Dichiara il modulo di questo file (opzionale per `main`) |
| `import m` | Importa il modulo `m`, chiamalo come `m.fn()` |
| `import m { a, b }` | Importa il modulo `m`, porta `a` e `b` nello scope |
| `import m as x` | Importa il modulo `m`, chiamalo come `x.fn()` |
| `import parent.child` | Importa un sottomodulo, chiamalo come `child.fn()` |
| `pub fn f()` | Esporta una funzione verso altri moduli |
| `pub const c = 1` | Esporta una costante |
| `pub struct S {}` | Esporta un tipo |
| `fn init()` | Eseguita una volta quando il modulo è importato |
| `@MOD` / `@FILE` | Nome del modulo corrente / percorso del file |
| `v run .` | Compila ed esegue il modulo main nella directory corrente |
| `v run file.v` | Compila ed esegue un file |
| `v doc m` | Stampa l'API pubblica del modulo `m` |

## Esercizi

1. Crea un modulo `greet` con `pub fn hello(name string) string`, importalo
   da `main.v`, ed esegui il progetto con `v run .`.
2. Dividi un programma in due file nello stesso modulo: un helper privato in
   `util.v` usato da `main.v`. Conferma che `v run main.v` fallisce e `v run .`
   riesce.
3. Aggiungi un sottomodulo `shapes/circle` e importalo come `shapes.circle`. Spiega
   perché la chiamata è `circle.area(2)` e non `shapes.circle.area(2)`.

## Avanti

[Visibilità](ch07-02-visibility.md)
