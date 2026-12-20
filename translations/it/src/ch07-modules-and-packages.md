# Capitolo 7: Moduli e Pacchetti

I programmi crescono dividendosi. V lo fa con i moduli: un modulo è una directory
di file `.v` con un unico namespace condiviso, e `import` è l'unico modo in cui un modulo
raggiunge un altro. Questo capitolo copre le regole di struttura, cosa un modulo espone ai
suoi importatori, e come i pacchetti viaggiano tra macchine con VPM.

## Le basi

Un modulo è una cartella. `main.v` alla radice del progetto è il modulo `main`, e
ogni sottocartella può essere un modulo a sé:

```
my_project/
├── v.mod
├── main.v
└── math/
    └── math.v
```

```v ignore
// math/math.v
module math

pub fn add(a int, b int) int {
    return a + b
}
```

```v ignore
// main.v
import math

fn main() {
    println(math.add(2, 3))
}
```

Il nome dell'importazione è il nome della cartella, e `pub` è ciò che rende `add` chiamabile
dall'esterno. Tutto ciò che non ha `pub` resta dentro il modulo.

Lo stesso meccanismo raggiunge la libreria standard:

```v
import math

fn main() {
    println(math.sqrt(144))
    println(math.min(3, 5))
}
```
```output
12.0
3
```

I moduli possono anche venire da VPM, il registro dei pacchetti di V. `v install` mette un
pacchetto nella cartella globale dei moduli e l'importazione è identica:

```bash
v install PACKAGE
```

## I tre pezzi

| Pagina | Domanda a cui risponde |
|---|---|
| [Sistema di Moduli](ch07-01-module-system.md) | Come sono organizzati file e cartelle in moduli, e come si risolve `import`? |
| [Visibilità](ch07-02-visibility.md) | Cosa può vedere e usare un altro modulo? |
| [VPM](ch07-03-vpm.md) | Come si installano, collegano, aggiornano e rimuovono i pacchetti? |

## Approfondimento

- **Un modulo è un namespace, non un file.** Ogni file `.v` in una directory
  condivide il namespace, quindi dividere un modulo in più file non cambia
  nulla per gli importatori.
- **L'importazione è per file.** Due file nello stesso modulo hanno ciascuno bisogno del proprio
  `import` prima di poter usare un altro modulo.
- **Il default è privato.** Funzioni, costanti, tipi e campi sono
  nascosti finché non sono marcati `pub`, e i campi di una struct hanno una loro visibilità
  separata da quella della struct.
- **I pacchetti sono moduli.** VPM non introduce un secondo tipo di
  dipendenza; mette solo i moduli dove il percorso di ricerca delle importazioni può trovarli.
- **`v.mod` descrive il progetto.** Nomina il progetto ed elenca le sue
  dipendenze; `v.mod.lock` registra le versioni risolte esatte.

## Errori comuni

| Errore | Cosa succede | Correzione |
|---|---|---|
| Cartella e dichiarazione `module` in disaccordo | `bad module definition` | Fai combaciare i nomi |
| `v run main.v` con helper in un altro file | `unknown function` | `v run .` |
| Dimenticare `pub` | `function ... is private` | Esportala |
| Importare un pacchetto non installato | `cannot import module ... (not found)` | `v install PACKAGE` |
| Riusare il nome di un modulo della libreria standard | Un conflitto di tipi a livello C | Scegli un nome unico |

## Riferimento

| Comando | Scopo |
|---|---|
| `v run .` | Compila ed esegue il modulo corrente |
| `v run file.v` | Compila ed esegue un file |
| `v doc MODULE` | Stampa l'API pubblica di un modulo |
| `v install PACKAGE` | Installa un pacchetto |
| `v search TERM` | Cerca su VPM |
| `v mod why MODULE` | Mostra la catena di importazioni di un modulo |

## Esercizi

1. Dividi un piccolo programma in `main.v` più un modulo `tools/` con una funzione
   pubblica e un helper privato.
2. Marca una struct `pub` ma lascia privati i suoi campi. Da un altro modulo, prova
   a leggere un campo e poi aggiungi un metodo pubblico che lo faccia per te.
3. Installa un pacchetto da VPM e importalo. Poi esegui `v list` e `v why` per
   vedere come il progetto lo conosce.

## Avanti

[Capitolo 8: Collezioni](ch08-collections.md)
