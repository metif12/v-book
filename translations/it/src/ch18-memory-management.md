# Capitolo 18: Approfondimento sulla Gestione della Memoria

Ogni valore in un programma vive da qualche parte: nel frame di stack di una funzione, o
sull'heap dove può sopravvivere al frame che l'ha creato. Chi libera poi la memoria
dell'heap - un garbage collector, il compilatore, o tu - è la scelta di cui parla
questo capitolo. La risposta predefinita di V funziona per quasi ogni programma; il
resto del capitolo è per i casi in cui te ne serve un'altra.


## In questo capitolo

- [Stack, heap e il collector](ch18-01-stack-heap-and-the-collector.md)
- [Strategie di memoria](ch18-02-memory-strategies.md)

## Approfondimento

### VGC: il collector di V

V include anche il proprio collector, scritto in V: `-gc vgc`. È un collector
mark-and-sweep tri-color concorrente con marcatura parallela e allocazione a classi
di dimensione, e poiché è codice V più un piccolo header di piattaforma, funziona anche
in cross-compilazione. Si seleziona esplicitamente:

```v
fn main() {
    $if vgc ? {
        println('using VGC')
    } $else {
        println('using another mode')
    }
}
```
```output
using another mode
```

Boehm è ancora il default; `-gc vgc` è opt-in. Le modalità disponibili sono
elencate nel riferimento.

### Controllo dell'ownership: `-ownership`

V ha un sistema di ownership opzionale, ispirato a Rust, che intercetta l'use-after-move
a tempo di compilazione. È disattivato per impostazione predefinita e si abilita con
`-ownership`. Traccia i valori posseduti - stringhe create con `.to_owned()` o
`.clone()`, e aggregati che contengono campi possessivi - e rifiuta l'uso di uno
dopo che è stato spostato:

```v ignore
fn main() {
    s1 := 'hello'.to_owned()
    s2 := s1          // s1 is moved into s2
    println(s1)       // error: use of moved value: `s1`
}
```

Assegnare un valore posseduto lo sposta; passarlo a una funzione per valore lo sposta
anche. `.clone()` crea invece una copia indipendente, e `&` prende in prestito senza
spostare:

```v
fn length(s &string) int {
    return s.len
}

fn main() {
    s := 'hello'
    n := length(&s)
    println(n)
    println(s)
}
```
```output
5
hello
```

La modalità ownership definisce un flag a tempo di compilazione `ownership`, così il codice
può adattarsi:

```v
fn main() {
    $if ownership ? {
        println('ownership checking on')
    } $else {
        println('ownership checking off')
    }
}
```
```output
ownership checking off
```

È un checker, non un sostituto del collector: un programma può essere compilato
con `-ownership` e qualsiasi modalità GC. Eseguilo su un programma che già funziona, e
correggi ciò che riporta - o lascialo spento, che è ciò che fanno la maggior parte dei
programmi.

### Layout delle struct: `sizeof`, packing e collocazione sull'heap

`sizeof` e `__offsetof` espongono ciò che il compilatore ha deciso su un tipo:

```v
struct Mixed {
    a u8
    b int
    c f64
}

fn main() {
    println(sizeof(int))
    println(sizeof(u8))
    println(sizeof(bool))
    println(sizeof(f64))
    println(sizeof(string))
    println(sizeof([]int))
    println(sizeof(Mixed))
    println(__offsetof(Mixed, a))
    println(__offsetof(Mixed, b))
    println(__offsetof(Mixed, c))
}
```
```output
8
1
1
8
24
48
24
0
8
16
```

Questi numeri valgono per una build a 64 bit. Una struct viene paddata così ogni campo
inizia a un offset allineato - ecco perché `Mixed` è più grande della somma dei suoi
campi. `@[packed]` rimuove il padding quando la dimensione conta più della velocità:

```v
@[packed]
struct Packed {
    a u8
    b int
}

struct Normal {
    a u8
    b int
}

fn main() {
    println(sizeof(Packed))
    println(sizeof(Normal))
}
```
```output
9
16
```

`@[heap]` è la direzione opposta: dice al compilatore di allocare sempre una
struct sull'heap, cosa che conta quando un riferimento ad essa deve sopravvivere alla
funzione che l'ha creata:

```v
@[heap]
struct Node {
mut:
    value int
}

fn make_node(value int) &Node {
    return &Node{value: value}
}

fn main() {
    node := make_node(7)
    println(node.value)
}
```
```output
7
```

### Struct of arrays: `@[soa]`

Per dati che vengono scanditi campo per campo - particelle, entità, colonne di una
tabella - un array di struct spreca cache: ogni elemento si trascina dietro tutti i
suoi campi. `@[soa]` fa generare al backend C un tipo struct-of-arrays complementare
per una struct: un array per campo, più `len` e `cap`, con
`_new`, `_push`, `_get`, `_free` e helper correlati. Il complementare è un tipo a
livello C, quindi lo raggiungi tramite interop con C:

```v
@[soa]
struct Particle {
    id   int
    name string
}

@[typedef]
struct C.Particle_SOA {
    len  int
    cap  int
    id   &int
    name &string
}

fn C.Particle_SOA_new(int, int) C.Particle_SOA
fn C.Particle_SOA_push(&C.Particle_SOA, Particle)
fn C.Particle_SOA_get(C.Particle_SOA, int) Particle
fn C.Particle_SOA_free(&C.Particle_SOA)

fn main() {
    mut soa := C.Particle_SOA_new(0, 2)
    for i in 0 .. 5 {
        C.Particle_SOA_push(&soa, Particle{id: i * 10, name: 'p' + i.str()})
    }
    last := C.Particle_SOA_get(soa, 4)
    println('${soa.len}:${soa.cap}:${last.id}:${last.name}')
    C.Particle_SOA_free(&soa)
    println('${soa.len}:${soa.cap}')
}
```
```output
5:8:40:p4
0:0
```

Percorrere ogni `id` tocca solo l'array `id` - è il punto del layout.

## Errori comuni

| Errore | Cosa succede | Correzione |
|---|---|---|
| Usare `byte` | `byte(65)` è `unknown function: byte` | Usa `u8`; `sizeof(u8) == 1` |
| `-gc none` in un programma di lunga durata | La memoria cresce senza limite | Tieni il collector, usa `-autofree`, o libera a mano |
| `-prealloc` in un server | Le arene vengono liberate in blocco, non per richiesta | Usa il collector o le arene con scope di `arena` |
| Passare due volte una stringa posseduta con `-ownership` | Errore di compilazione: use of moved value | Fanne `.clone()` o passa `&s` |
| Usare un valore dopo `free()` | Comportamento indefinito - la memoria può essere riusata | Libera solo ciò che non usi più |
| Aspettarsi che l'assegnazione di `[]int` copi | Entrambi i nomi condividono il buffer | Chiama `.clone()` |
| Stampare un indirizzo come se fosse stabile | Cambia tra esecuzioni e build | Non confrontare mai indirizzi stampati |

## Riferimento

### Flag del collector e della memoria

| Flag | Effetto |
|---|---|
| (predefinito) / `-gc boehm` | Collector conservativo Boehm |
| `-gc boehm_full`, `-gc boehm_incr` | Collezione completa / incrementale-generazionale |
| `-gc boehm_full_opt`, `-gc boehm_incr_opt` | Varianti ottimizzate delle due |
| `-gc boehm_leak` | Modalità di rilevamento perdite per `gc_check_leaks()` |
| `-gc none` | Nessun collector; libera a mano o lascia pulire il sistema operativo |
| `-gc vgc` | Il collector mark-and-sweep concorrente di V |
| `-autofree` | Inserisce free dove i valori muoiono |
| `-manualfree` | Non le inserisce |
| `-prealloc` | Allocazione ad arena per programmi batch di breve durata |
| `-ownership` | Controllo move/borrow a tempo di compilazione |
| `-race` | Rilevatore di race; non usa GC né `-prealloc` |

### Attributi di allocazione

| Attributo | Effetto |
|---|---|
| `@[heap]` | Alloca sempre la struct sull'heap |
| `@[packed]` | Rimuove il padding tra i campi |
| `@[soa]` | Genera un tipo struct-of-arrays complementare |

### Funzioni runtime

| Funzione | Significato |
|---|---|
| `gc_collect()` | Esegue subito una collezione (se c'è un collector) |
| `gc_heap_usage()` | `GCHeapUsage{heap_size, free_bytes, total_bytes, unmapped_bytes, bytes_since_gc}` |
| `gc_memory_use()` | Byte dei blocchi allocati attualmente in uso |
| `gc_check_leaks()` | Riporta le perdite sotto `-gc boehm_leak`; altrimenti no-op |
| `free(ptr)` | Libera un puntatore (in `unsafe`) |
| `container.free()` | Libera un array, una mappa o una stringa (in `unsafe`) |

### Condizioni a tempo di compilazione

| Condizione | Vera quando |
|---|---|
| `prealloc` | Compilato con `-prealloc` |
| `autofree` | Compilato con `-autofree` |
| `ownership ?` | Compilato con `-ownership` |
| `gcboehm` | Usa Boehm |
| `vgc ?` | Usa VGC |

## Esercizi

1. Esegui l'esempio dell'uso dell'heap con il GC predefinito e con `-gc none`, e spiega ogni booleano.
2. Scrivi una struct con un campo stringa, passala per valore a una funzione due volte sotto `-ownership`, leggi l'errore, poi correggilo con un parametro `&`.
3. Aggiungi `@[packed]` a una struct che contiene un `u8` e un `int`, e confronta `sizeof` con e senza.

## Avanti

[Capitolo 19: Tooling](ch19-tooling.md)
