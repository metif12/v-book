# Garbage Collection

Ogni allocazione sull'heap ha bisogno di qualcuno che la liberi. La risposta predefinita di V è un garbage
collector: trova la memoria a cui più nulla punta e la recupera. La maggior parte dei
programmi mantiene quel default e non ci pensa mai.

## Il collector predefinito

V usa il garbage collector conservativo Boehm-Demers-Weiser a meno che tu non chieda
un'altra modalità. "Conservativo" significa che tratta come puntatore qualsiasi cosa
che sembri un puntatore: può tenere vivo un oggetto un po' più a lungo del necessario, ma
non libera mai uno che è ancora raggiungibile.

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

Non chiami mai `free()` per questo. Il compromesso è un po' di CPU per il tracing,
e memoria che può essere restituita più tardi di quanto vorresti.

## Scegliere una modalità

| Modalità | Flag | Chi libera | Ideale per |
|---|---|---|---|
| Boehm GC (predefinita) | `-gc boehm` o niente | Il collector | Programmi ordinari, server, qualsiasi cosa di lunga durata |
| Nessun collector | `-gc none` | Tu, o il sistema operativo all'uscita | Strumenti di breve durata, compilatori, batch job |
| Arena | `-prealloc` | Tutto insieme, all'uscita | Lavoro batch monouso, single-threaded |
| Autofree | `-autofree` | Il compilatore inserisce le free | Programmi che non devono eseguire un collector |

## -gc none

```bash
v -gc none main.v
```

Non viene raccolto nulla. La memoria resta finché non la liberi o il processo esce. Per
uno strumento che gira una volta ed esce - un compilatore, un convertitore, uno script - è
spesso un grande guadagno: niente tracing, niente pause, e il sistema operativo recupera
tutto all'uscita.

Quello a cui rinunci: un ciclo di riferimenti perde memoria, e un programma di lunga durata cresce
senza limite a meno che non liberi a mano con `unsafe { ptr.free() }` (vedi
[Gestione della Memoria](ch04-ownership-and-memory.md)).

## -prealloc

```bash
v -prealloc main.v
```

Le allocazioni vengono da grandi arene, e tutto viene liberato quando il processo
esce. Si adatta a programmi di breve durata, single-threaded, in stile batch - non a
server.

## -autofree

Il compilatore inserisce le free dove un valore smette di essere usato. È più severo
del collector: condividere un valore in un modo che il compilatore non riesce a seguire viene rifiutato
invece che perduto. [Autofree](ch04-03-autofree.md) lo copre.

## Novità nella 0.5.x

V 0.5.2 ha aggiunto due funzionalità di memoria che vale la pena conoscere:

- **VGC** - un collector mark-and-sweep tri-color concorrente scritto in V
  (tradotto da Go), accanto alle modalità classiche sopra.
- **`-ownership`** - un checker opzionale a tempo di compilazione che rifiuta l'uso di un
  valore dopo che è stato spostato:

```bash
v -ownership file.v
```

```v ignore
fn main() {
    s1 := 'hello'.to_owned()
    s2 := s1          // s1 is moved into s2
    println(s1)       // error: use of moved value: `s1`
}
```

## Build con race detection

`-race` richiede il collector predefinito: `-gc none` e `-prealloc` nascondono
le allocazioni a ThreadSanitizer. Un programma su cui vuoi fare race-testing è un programma
che esegui sotto il GC.

## Approfondimento

- Boehm ferma il mondo mentre traccia. Un ciclo caldo sensibile alla latenza dovrebbe
  allocare poco, o le pause appariranno nella coda.
- La memoria non viene restituita subito al sistema operativo, quindi l'RSS di un processo
  può restare alto dopo un picco. È normale per i collector.
- `v -stats run main.v` riporta le allocazioni - misura prima di cambiare modalità.

## Riferimento

| Flag | Effetto |
|---|---|
| (predefinito) / `-gc boehm` | Collector tracing Boehm |
| `-gc none` | Nessun collector; pulizia manuale o del sistema operativo |
| `-prealloc` | Allocazione ad arena, liberata all'uscita |
| `-autofree` | Free inserite dal compilatore |
| `-ownership` | Controllo degli spostamenti a tempo di compilazione (non un collector) |
| `-race` | Rilevatore di race; richiede il collector predefinito |

## Esercizi

1. Compila lo stesso programma con il GC predefinito e con `-gc none`, e confronta l'output di `v -stats run`.
2. Spiega perché un server non dovrebbe essere compilato con `-prealloc`.
3. Perché `-race` rifiuta di funzionare con `-gc none`?

## Il garbage collector predefinito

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

## Allocazione ad arena: `-prealloc`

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

## Avanti

[Autofree](ch04-03-autofree.md)
