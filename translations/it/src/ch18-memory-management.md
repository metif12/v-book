# Capitolo 18: Approfondimento sulla Gestione della Memoria

Ogni valore in un programma vive da qualche parte: nel frame di stack di una funzione, o
sull'heap dove può sopravvivere al frame che l'ha creato. Chi libera poi la memoria
dell'heap - un garbage collector, il compilatore, o tu - è la scelta di cui parla
questo capitolo. La risposta predefinita di V funziona per quasi ogni programma; il
resto del capitolo è per i casi in cui te ne serve un'altra.

## Le basi

### Stack e heap

Gli scalari locali e le struct piccole vivono sullo stack. Costano poco: allocarne uno è
spostare il puntatore dello stack, e liberarlo avviene automaticamente quando la
funzione ritorna.

La memoria heap è diversa. Viene allocata su richiesta, condivisa tramite puntatori,
e liberata separatamente. Stringhe, array e mappe sono appoggiati all'heap, e una struct
il cui indirizzo sfugge a una funzione viene promossa all'heap dal compilatore.

Ecco perché copiare si comporta diversamente per i due gruppi:

```v
struct Point {
mut:
    x int
    y int
}

fn main() {
    a := Point{x: 1, y: 2}
    mut b := a
    b.x = 99
    println('a.x = ${a.x}, b.x = ${b.x}')

    mut xs := [1, 2, 3]
    mut ys := xs
    ys[0] = 99
    println(xs)
    println(ys)
}
```
```output
a.x = 1, b.x = 99
[99, 2, 3]
[99, 2, 3]
```

Una struct è un valore: `b := a` la copia, quindi `a` resta intatto. Una variabile
array è un piccolo header che punta a un buffer condiviso: `ys := xs` copia l'header, quindi
entrambi i nomi vedono gli stessi elementi. Usa `.clone()` quando vuoi un array
indipendente.

### Il garbage collector predefinito

Per impostazione predefinita V include un garbage collector: la memoria heap a cui più
nulla punta viene recuperata per te. Allochi normalmente e non chiami mai `free`:

```v
fn main() {
    mut names := []string{}
    for i in 0 .. 100 {
        names << 'name ${i}'
    }
    println(names.len)
}
```
```output
100
```

Il collector predefinito è quello di Boehm-Demers-Weiser (`-gc boehm`). Traccia ciò
che il programma può ancora raggiungere e recupera il resto: la memoria a cui nulla
punta viene liberata, e la memoria ancora raggiungibile viene tenuta, anche se
viene tenuta un po' più a lungo del necessario.

Puoi chiedere al collector cosa sta facendo. `gc_heap_usage()` restituisce una
struct `GCHeapUsage` e `gc_memory_use()` restituisce i byte in uso:

```v
fn main() {
    mut data := []int{len: 1000, init: 1}
    data << 2
    usage := gc_heap_usage()
    println(usage.heap_size > 0)
    println(usage.total_bytes > 0)
    println(gc_memory_use() > 0)
    gc_collect()
    println(data.len)
}
```
```output
true
true
true
1001
```

Lo stesso programma compilato con `-gc none` stampa `false` tre volte: senza un
collector non c'è nulla da riportare.

### Spegnere il collector: `-gc none`

`-gc none` disabilita del tutto il collector. La memoria resta allocata finché non la
liberi o il processo esce:

```v
fn main() {
    mut data := []int{len: 1000, init: 0}
    for i in 0 .. 1000 {
        data[i] = i * 2
    }
    println(data[500])
    unsafe {
        data.free()
    }
}
```
```output
1000
```

Per uno strumento breve - un compilatore, un convertitore, uno script - spesso è un
guadagno: niente tracing, niente pause, e il sistema operativo recupera tutto
all'uscita. Per un programma di lunga durata è una perdita, a meno che tu non
liberi con cura.

`free()` funziona sui puntatori e sui contenitori integrati. Appartiene a un blocco
`unsafe` - il compilatore avvisa quando viene chiamato fuori:

```bash
v -gc none main.v
```

### Autofree

`-autofree` fa inserire al compilatore le chiamate a `free` dove finisce la vita di
un valore, così meno oggetti raggiungono mai il collector:

```v
fn build(n int) []int {
    mut data := []int{}
    for i in 0 .. n {
        data << i
    }
    return data
}

fn main() {
    result := build(4)
    println(result)
}

// v -autofree main.v
```
```output
[0, 1, 2, 3]
```

Il compilatore libera ciò che può dimostrare morto e lascia il resto al GC, quindi
autofree non è un interruttore che elimina il collector - è un complemento. È
ancora marcato work-in-progress; il collector predefinito resta la scelta sicura.
`-manualfree` disattiva le free inserite, per build o per funzione con
`@[manualfree]`.

### Allocazione ad arena: `-prealloc`

`-prealloc` alloca da grandi arene e le libera in blocco. È pensato per
programmi di breve durata, single-threaded e in stile batch - la stessa nicchia di
`-gc none`, senza le free manuali:

```v
fn main() {
    $if prealloc {
        println('arena allocation')
    } $else {
        println('default allocation')
    }
}
```
```output
default allocation
```

`v -prealloc run main.v` stampa `arena allocation`. La condizione `$if prealloc`
permette al codice di libreria di adattarsi alla modalità.

Per arene con scope dentro un programma, importa il modulo `arena`. Mentre un'arena è
impilata su un thread, le allocazioni di quel thread vengono da essa e sono rilasciate
insieme:

```v
import arena

fn main() {
    mut a := arena.new()
    mut results := []string{}
    for i in 0 .. 3 {
        a.push()
        s := 'iteration ${i}: ' + 'x'.repeat(i)
        a.pop()
        results << s.clone()
        a.reset()
    }
    a.free()
    println(results)
}
```
```output
['iteration 0: ', 'iteration 1: x', 'iteration 2: xx']
```

Il `clone()` copia ogni risultato fuori dall'arena prima che `reset()` riusi la sua
memoria. Le arene tengono la memoria limitata nei programmi di lunga durata costruiti con
`-gc none`.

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
