# Riferimenti

Un riferimento - scritto `&T` - è un valore che punta a un altro valore. Ha
due usi quotidiani: evitare di copiare grandi dati, e permettere a una funzione di cambiare il
valore del chiamante.

## Indirizzi e dereferenziazione

`&x` è l'indirizzo di `x`; `*p` legge il valore all'indirizzo `p`:

```v
struct Point {
    x int
    y int
}

fn main() {
    x := 42
    p := &x
    println(*p)      // * reads through the pointer
    pt := Point{x: 1, y: 2}
    q := &pt
    println(q.x)     // fields are dereferenced automatically
    println((*q).y)  // the explicit form
}
```
```output
42
1
2
```

`p` è un `&int` e `q` è un `&Point`. Il tipo dice cosa c'è dall'altra parte.

## Riferimenti come parametri

Un parametro puntatore evita di copiare una struct grande. Per cambiare il valore dietro di esso,
sia il parametro sia l'argomento devono essere marcati `mut`:

```v
struct Counter {
mut:
    n int
}

fn bump(mut c &Counter) {
    c.n++
}

fn main() {
    mut c := Counter{}
    bump(mut &c)
    println(c.n)
}
```
```output
1
```

La forma usuale è la stessa idea senza scrivere `&` al punto di chiamata: un parametro
struct `mut` viene comunque passato per riferimento:

```v
struct Counter {
mut:
    n int
}

fn bump(mut c Counter) {
    c.n++
}

fn main() {
    mut c := Counter{}
    bump(mut c)
    println(c.n)
}
```
```output
1
```

`mut` è permesso solo per array, interfacce, mappe, puntatori, struct e
i loro alias. Un numero non si può passare mutabilmente - restituisci il nuovo valore:

```v
fn inc(x int) int {
    return x + 1
}

fn main() {
    n := 41
    println(inc(n))
}
```
```output
42
```

## Gli array sono già simili a riferimenti

Una variabile array contiene un header che punta al suo buffer, quindi una funzione con un
parametro array `mut` cambia gli elementi del chiamante:

```v
fn modify(mut arr []int) {
    arr << 42
}

fn main() {
    mut data := [1, 2, 3]
    modify(mut data)
    println(data)
}
```
```output
[1, 2, 3, 42]
```

## Metodi con receiver puntatore

I metodi sono funzioni con un receiver; `mut` sul receiver funziona allo stesso
modo (vedi [Struct](ch05-structs.md)):

```v
struct Counter {
mut:
    n int
}

fn (mut c Counter) inc() {
    c.n++
}

fn main() {
    mut c := Counter{}
    c.inc()
    println(c.n)
}
```
```output
1
```

## Durate: un riferimento non deve sopravvivere al suo valore

Un riferimento è valido solo finché il valore a cui punta è vivo. Restituire
l'indirizzo di una variabile locale è un bug - il frame è sparito quando il chiamante lo legge:

```v ignore
fn bad() &int {
    x := 42
    return &x // the frame dies: this address is stale
}
```

V non ha annotazioni di durata in stile Rust; controlla ciò che può a tempo di
compilazione, e il resto è responsabilità tua.

## Approfondimento

- L'indirizzo di una locale è un indirizzo di stack. `&x` è permesso nel codice safe, ma
  memorizzarlo oltre la vita della variabile non è safe.
- L'aritmetica dei puntatori (`p + 1`) è disponibile solo dentro `unsafe` - vedi
  [Capitolo 12: Funzionalità Avanzate](ch12-advanced-features.md).
- L'interop con C passa puntatori grezzi (`voidptr`) attraverso il confine; le regole per
  tenerli vivi sono in [Interop con C](ch15-c-interop.md).

## Errori comuni

| Errore | Cosa succede | Correzione |
|---|---|---|
| `fn f(mut x int)` | Errore di compilazione: gli argomenti mutabili sono permessi solo per array, interfacce, mappe, puntatori, struct o i loro alias | Restituisci il nuovo valore |
| `bump(c)` per `fn bump(mut c Counter)` | Errore di compilazione: l'argomento non è mutabile | Chiama `bump(mut c)` |
| Leggere attraverso un puntatore obsoleto | Comportamento indefinito | Tieni vivo il proprietario |
| Aspettarsi che `&` copi | Punta; non clona | Usa `.clone()` per una copia |

## Riferimento

| Forma | Significato |
|---|---|
| `&x` | Indirizzo di `x` |
| `p := &T{}` | Puntatore a un nuovo valore struct |
| `*p` | Il valore a cui punta `p` |
| `p.field` | Accesso al campo attraverso un puntatore (auto-dereferenziazione) |
| `fn f(x &T)` | Leggere attraverso un puntatore |
| `fn f(mut x &T)` + `f(mut &x)` | Cambiare attraverso un puntatore |
| `fn f(mut x T)` + `f(mut x)` | Il modo usuale di cambiare un argomento struct |

## Esercizi

1. Scrivi `fn swap(mut a int, mut b int)` - poi spiega perché non compila, e scrivi invece `swap(a int, b int) (int, int)`.
2. Crea una struct `Counter` con i metodi `inc()` e `reset()` e chiama entrambi.
3. Prevedi cosa stampa `println(*q)` per un `&Point` - poi verifica.

## Avanti

[Memory Internals](ch04-05-memory-internals.md)
