# Stack, Heap and the Collector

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
