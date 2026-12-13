# Tipo Option

Un option è un valore che può essere assente: `?T` è o un `T` o `none`. V non ha
`null`, quindi "qui non c'è nulla" è un tipo che il compilatore ti obbliga a gestire.
Una ricerca in mappa che non trova o una ricerca che non trova nulla restituisce un option.

## Le basi

Una funzione che restituisce `?T` o restituisce un valore o `none`:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    println(half(10) or { -1 })
    println(half(7) or { -1 })
    println(half(10))
}
```
```output
5
-1
Option(5)
```

Il blocco `or` gira solo quando il risultato è `none`, e la sua ultima espressione è
il fallback. Stampare un option direttamente mostra il suo wrapper: `Option(5)`.

## Creare un option

Qualsiasi espressione può essere trasformata in un option con un cast, e diverse operazioni
standard restituiscono già un option - una ricerca in mappa, per esempio:

```v
fn main() {
    a := ?int(42)
    b := ?int(none)
    println(a or { 0 })
    println(b or { 8080 })
    m := {
        'v': 1
    }
    println(m['v'] or { 0 })
    println(m['missing'] or { 0 })
}
```
```output
42
8080
1
0
```

Anche un campo di struct può essere opzionale, ed è così che una config esprime "non impostato":

```v
struct Config {
mut:
    port ?int
}

fn main() {
    mut c := Config{}
    println(c.port or { 80 })
    c.port = 8080
    println(c.port or { 80 })
    c.port = none
    println(c.port or { 80 })
}
```
```output
80
8080
80
```

## Scompattare

Quattro forme coprono la maggior parte del codice. La prima è un default:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    println(half(10) or { 0 })
    println(half(8) or { panic('no half') })
}
```
```output
5
4
```

La seconda lascia la funzione - `or { return }` in `main`, `or { return none }`
in un'altra funzione option:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn quarter(n int) ?int {
    h := half(n) or { return none }
    return h / 2
}

fn main() {
    println(quarter(8) or { -1 })
    println(quarter(7) or { -1 })
}
```
```output
2
-1
```

La terza è la guardia `if`, che scompatta solo nel suo ramo di successo:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    if x := half(10) {
        println('half is ${x}')
    } else {
        println('no half')
    }
    if x := half(7) {
        println('half is ${x}')
    } else {
        println('no half')
    }
}
```
```output
half is 5
no half
```

La quarta propaga `none` al chiamante con `?`:

```v
fn inner(n int) ?int {
    if n < 0 {
        return none
    }
    return n * 2
}

fn outer(n int) ?int {
    x := inner(n)?
    return x + 1
}

fn main() {
    println(outer(3) or { -1 })
    println(outer(-1) or { -1 })
}
```
```output
7
-1
```

`?` è permesso solo in una funzione che restituisce a sua volta un option.

## Approfondimento

**`or` deve produrre il tipo del valore, o uscire.** `x or { none }` è un errore di
compilazione: il blocco deve fornire un `int`, non `none`. Scrivi `or { return none }`
quando vuoi propagare.

**Un option non è un booleano.** `if x` dove `x` è `?int` fallisce con "non-bool
type `?int` used as if condition". Usa `if x != none`, una guardia `if`, o `or`.

**`if x != none` scompatta solo dentro il ramo.** Fuori, `x` è di nuovo un option:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    x := half(10)
    if x != none {
        println(x + 1)
    }
    println(x)
}
```
```output
6
Option(5)
```

La prima riga stampa `6`; la seconda stampa `Option(5)`, perché il controllo non
ha cambiato la variabile.

**Neanche `match` scompatta.** Un ramo `none` funziona, ma il ramo `else`
riceve ancora l'option:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    x := half(10)
    match x {
        none { println('none') }
        else { println('some ${x}') }
    }
}
```
```output
some Option(5)
```

Stampa `some Option(5)`. Preferisci `or` o la guardia `if` quando vuoi il
valore scompattato.

**Gli option si confrontano per valore.** `==` e `!=` funzionano tra due option dello
stesso tipo, e contro `none`:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    a := half(10)
    b := half(10)
    c := half(8)
    println(a == b)
    println(a == c)
    println(a == none)
}
```
```output
true
false
false
```

**`?` e `!` non sono intercambiabili.** `?` propaga solo un option; su una
chiamata result è deprecato ("propagating a Result like an Option is
deprecated, use `r(n)!`"). `!` su una chiamata option è un errore di compilazione.

## Errori comuni

| Errore | Cosa succede | Correzione |
|---|---|---|
| `x := f()` quando `f` restituisce `?T` | Errore di compilazione: la chiamata deve avere un blocco `or` o `?` | Aggiungi `or { ... }` o propaga |
| `if x` dove `x` è `?int` | Errore di compilazione: tipo non-bool | `if x != none` o una guardia `if` |
| `or { none }` | Errore di compilazione: il blocco deve fornire un `T` | `or { return none }` |
| `f()!` su una funzione option | Errore di compilazione: `!` propaga i Result | `f()?` o `or` |
| `r()?` su una funzione result | Errore di deprecazione | `r()!` |
| Usare `x` come `int` dopo `if x != none` | È ancora un option | Tieni l'uso dentro il ramo |
| Dare per scontato che `match` `else` scompatti | Contiene ancora l'option | Usa `or` o una guardia |

## Riferimento

| Forma | Significato |
|---|---|
| `?T` | Un `T` o `none` |
| `none` | Il valore assente |
| `?int(x)` | Un valore option esplicito |
| `x or { fallback }` | Scompatta, o usa il fallback |
| `x or { return none }` | Scompatta, o propaga |
| `x or { panic('message') }` | Scompatta, o interrompi |
| `x?` | Propaga `none` (il chiamante restituisce `?T`) |
| `if x := f() { } else { }` | Scompatta nel ramo di successo |
| `if x != none { }` | Controlla, scompattato dentro il ramo |
| `m[key]` | Una ricerca in mappa, già un option |
| `x == y`, `x == none` | Uguaglianza tra option |

## Esercizi

1. Scrivi `first_even(items []int) ?int` che restituisce il primo numero pari, o
   `none`. Chiamala con un default e con la propagazione `?`.
2. Dai a una struct un campo opzionale. Leggilo con `or`, assegna `none`, leggilo
   di nuovo, e spiega i due output.
3. Chiama una funzione `?int` da dentro una funzione `!int`. Leggi l'errore, poi
   correggilo con un blocco `or` che restituisce un errore.

## Avanti

[Tipo Result](ch09-02-result-type.md)
