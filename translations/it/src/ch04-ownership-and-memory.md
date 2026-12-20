# Capitolo 4: Ownership e Memoria

Ogni programma gestisce la memoria: crea valori, li usa, e alla fine
deve lasciarli andare. I linguaggi differiscono su chi è responsabile di quest'ultimo passo.
La risposta di V è sicura per impostazione predefinita - un garbage collector - con modi espliciti
di prendere il controllo quando ti serve.

Questo capitolo costruisce il modello mentale. Le cinque sezioni vanno più a fondo:

- [Stack e Heap](ch04-01-stack-and-heap.md) - dove vivono i valori.
- [Garbage Collection](ch04-02-garbage-collection.md) - la politica predefinita per liberare memoria.
- [Autofree](ch04-03-autofree.md) - liberare senza un collector.
- [Riferimenti](ch04-04-references.md) - come i valori vengono condivisi e cambiati.
- [Memory Internals](ch04-05-memory-internals.md) - layout, attributes and the collector reference.

## Il modello in un'immagine

Tre domande coprono tutto il capitolo:

1. **Dove vive un valore?** Sullo stack (veloce, piccolo, liberato al ritorno) o sull'heap (dinamico, condiviso, liberato da una politica).
2. **Chi libera la memoria dell'heap?** Per impostazione predefinita il garbage collector Boehm. Puoi scegliere invece `-gc none`, `-prealloc` o `-autofree`.
3. **Chi può cambiare un valore?** Solo una variabile `mut` o un argomento `mut` - e per un campo di struct, solo un campo dichiarato `mut`.

## Copiare versus condividere

I tipi valore si copiano sull'assegnazione:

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
    println(a)
    println(b)
}
```
```output
Point{
    x: 1
    y: 2
}
Point{
    x: 99
    y: 2
}
```

`a` è invariato: `b` è una copia indipendente.

Gli array si comportano diversamente - la variabile è un header che punta a un buffer
condiviso:

```v
fn main() {
    mut a := [1, 2, 3]
    mut b := a
    b[0] = 99
    println(a)
}
```
```output
[99, 2, 3]
```

Entrambi stampano `[99, 2, 3]`. Usa `.clone()` quando vuoi un array indipendente.
[Riferimenti](ch04-04-references.md) spiega i dettagli.

## Scegliere una politica di memoria

| La tua situazione | Usa |
|---|---|
| Un programma ordinario, un server | Il GC predefinito - non fare nulla |
| Uno strumento o batch job di breve durata | `-gc none` |
| Lavoro batch monouso, single-threaded | `-prealloc` |
| Non puoi distribuire un collector | `-autofree` |
| Intercettare use-after-move a tempo di compilazione | `-ownership` |
| Vuoi testare le race | Il GC predefinito più `-race` |

Le modalità sono confrontate in [Garbage Collection](ch04-02-garbage-collection.md).

## Novità nella 0.5.x

V 0.5.2 ha aggiunto VGC (un collector mark-and-sweep concorrente) e il checker opzionale
`-ownership` che rifiuta l'uso di un valore dopo che è stato spostato. Entrambi
sono coperti in [Garbage Collection](ch04-02-garbage-collection.md).

## Riepilogo

Ora conosci la forma della storia della memoria di V: collocazione su stack e heap, un GC per
impostazione predefinita, modalità manuali opzionali, e `mut` che controlla cosa può cambiare. Nel
prossimo capitolo guardiamo le struct - il modo principale di raggruppare dati in V.

## Avanti

[Capitolo 5: Struct](ch05-structs.md)
