# Funzioni

Una funzione è un pezzo di lavoro con un nome: le dai un nome, i valori che le servono
(parametri), e ciò che restituisce (il tipo di ritorno). V ha funzioni semplici
e metodi sui tipi - questa pagina copre le funzioni semplici; i metodi sono in
[Struct](ch05-structs.md).

## Dichiarare e chiamare

```v
fn add(a int, b int) int {
    return a + b
}

fn main() {
    result := add(2, 3)
    println(result)
}
```
```output
5
```

Leggendo la firma da sinistra a destra: `fn`, il nome, i parametri come
coppie `name type`, poi il tipo di ritorno. `main` è speciale: non prende
parametri e non restituisce nulla.

## I parametri sono immutabili

Come ogni variabile, un parametro è di sola lettura a meno che non sia dichiarato altrimenti:

```v ignore
fn inc(x int) {
    x++ // error: `x` is immutable
}
```

`mut` è permesso solo per array, interfacce, mappe, puntatori e struct.
Per un numero, restituisci invece il nuovo valore:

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

Quando l'argomento è una struct o un array, `mut` permette alla funzione di cambiare il
valore del chiamante - questo è coperto in
[Ownership e Memoria](ch04-ownership-and-memory.md).

## Restituire valori

Una funzione può non restituire nulla, restituire un valore, o diversi:

```v
fn greet(name string) {
    println('Hello, ${name}!')
}

fn divmod(a int, b int) (int, int) {
    return a / b, a % b
}

fn main() {
    greet('World')
    q, r := divmod(17, 5)
    println('quotient: ${q}, remainder: ${r}')
}
```
```output
Hello, World!
quotient: 3, remainder: 2
```

`(int, int)` è una tupla di tipi di ritorno. Al punto di chiamata puoi scompattarli
tutti, o scartarne uno con `_`:

```v
fn divmod(a int, b int) (int, int) {
    return a / b, a % b
}

fn main() {
    q, _ := divmod(17, 5)
    println(q)
}
```
```output
3
```

`return` ferma anche la funzione in anticipo, il che è spesso più chiaro che annidare:

```v
fn sign(n int) string {
    if n < 0 {
        return 'negative'
    }
    if n > 0 {
        return 'positive'
    }
    return 'zero'
}

fn main() {
    println(sign(-5))
    println(sign(0))
    println(sign(3))
}
```
```output
negative
zero
positive
```

## Funzioni variadiche

Un parametro scritto `...T` accetta un numero qualsiasi di argomenti di tipo `T`, legati
come un array:

```v
fn sum(nums ...int) int {
    mut total := 0
    for n in nums {
        total += n
    }
    return total
}

fn main() {
    println(sum(1, 2, 3))
    println(sum(10, 20))
}
```
```output
6
30
```

## Le funzioni sono hoisted

Una funzione può essere chiamata prima della riga che la dichiara:

```v
fn main() {
    println(add(2, 3))
}

fn add(a int, b int) int {
    return a + b
}
```
```output
5
```

## Funzioni come valori

Il tipo di una funzione si scrive `fn (int) int` - i parametri tra parentesi, poi
il tipo di ritorno. Questo rende le funzioni passabili come qualsiasi altro valore:

```v
fn apply(f fn (int) int, x int) int {
    return f(x)
}

fn double(x int) int {
    return x * 2
}

fn main() {
    println(apply(double, 21))
    square := fn (x int) int {
        return x * x
    }
    println(apply(square, 7))
}
```
```output
42
49
```

Le funzioni anonime scritte con `fn (...) { ... }` sono coperte più a fondo
in [Funzionalità Funzionali](ch13-functional-features.md).

## Ricorsione

Una funzione può chiamare se stessa; il caso base la ferma:

```v
fn fact(n int) int {
    if n <= 1 {
        return 1
    }
    return n * fact(n - 1)
}

fn main() {
    println(fact(5))
}
```
```output
120
```

## Funzioni che possono fallire

Un tipo di ritorno `?T` significa "un valore o niente", e `!T` significa "un valore o un
errore". Il chiamante deve gestire il fallimento prima di usare il valore:

```v ignore
fn parse_port(s string) !int {
    n := s.int()
    if n < 1 || n > 65535 {
        return error('not a port: ${s}')
    }
    return n
}
```

Questo è l'argomento di [Gestione degli Errori](ch09-error-handling.md).

## Approfondimento

- Le funzioni non hanno valori di parametri predefiniti e V non ha overloading: ogni
  nome è dichiarato una volta.
- Tutto ciò che è dichiarato dentro una funzione è locale ad essa; nulla esce
  se non attraverso il valore di ritorno (o un argomento `mut`).
- `@[inline]` chiede al compilatore di inlineare una funzione piccola - un suggerimento per
  i percorsi caldi, coperto in [Prestazioni](ch22-performance-and-benchmarking.md).

## Errori comuni

| Errore | Cosa succede | Correzione |
|---|---|---|
| `mut` su un parametro `int` | Errore di compilazione: gli argomenti mutabili sono permessi solo per array, interfacce, mappe, puntatori, struct o i loro alias | Restituisci il nuovo valore |
| Cambiare un parametro | Errore di compilazione: è immutabile | Dichiara `mut` (struct/array) o restituisci un valore |
| Dimenticare il tipo di ritorno | La funzione non può restituire un valore | Aggiungi `int`, `string`, ... dopo i parametri |
| Due funzioni con lo stesso nome | Errore di compilazione | Rinomina una |

## Esercizi

1. Scrivi `max(a int, b int) int` senza usare una funzione built-in.
2. Scrivi `count_vowels(s string) int`, poi stampala per `'naïve'`.
3. Scrivi una `fib(n int) int` ricorsiva e confronta `fib(10)` con una versione iterativa.

## Avanti

[Commenti](ch03-04-comments.md)
