# Strategie di memoria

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

## Autofree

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
