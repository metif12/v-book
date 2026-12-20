# Pattern Matching

`match` è il ramo multiplo di V. Confronta un valore con una lista di
pattern, esegue il primo ramo che combacia e - a differenza di uno `switch` in molti
linguaggi - è un'espressione, quindi l'intero costrutto può produrre un valore.
Funziona su numeri, stringhe, rune, enum, option e tipi sum, il che lo rende
il compagno naturale del [Capitolo 6](ch06-enums-and-sum-types.md).

## Le basi

Ogni ramo è un pattern seguito da un blocco. `else` cattura ciò che nessun pattern
ha catturato:

```v
fn grade(n int) string {
    return match n {
        0, 1, 2 { 'low' }
        3...5 { 'mid' }
        6...100 { 'high' }
        else { 'other' }
    }
}

fn main() {
    for n in [0, 4, 6, 101] {
        println('${n}: ${grade(n)}')
    }
}
```
```output
0: low
4: mid
6: high
101: other
```

Le virgole elencano diversi valori per un ramo, e `a...b` è un intervallo inclusivo:
`3...5` combacia con `3`, `4` e `5`. Il ramo `else` cattura i valori che i pattern
non coprono - senza di esso, un `int` non gestito produce silenziosamente il valore
zero.

La stessa forma funziona sulle stringhe, e l'espressione finale del ramo scelto è
il valore dell'intero `match`:

```v
fn shell(os_name string) string {
    return match os_name {
        'windows' { 'PowerShell' }
        'linux' { 'bash' }
        else { 'unknown' }
    }
}

fn main() {
    println(shell('windows'))
    println(shell('linux'))
    println(shell('plan9'))
}
```
```output
PowerShell
bash
unknown
```

## Fare match su condizioni

Fare match su `true` trasforma `match` in una catena `if - else if - else`:

```v
fn size(n int) string {
    return match true {
        n > 10 { 'big' }
        n > 3 { 'medium' }
        else { 'small' }
    }
}

fn main() {
    println(size(20))
    println(size(5))
    println(size(1))
}
```
```output
big
medium
small
```

È il modo idiomatico di scrivere rami con guardia - una condizione per
ramo, in ordine di priorità.

## Enum

Per un enum, `.variant` è la scorciatoia per `Enum.variant`, e i rami si leggono
come una macchina a stati:

```v
enum Direction {
    north
    south
    east
    west
}

fn turn(d Direction) string {
    return match d {
        .north { 'turning north' }
        .south { 'turning south' }
        .east { 'turning east' }
        .west { 'turning west' }
    }
}

fn main() {
    println(turn(.north))
    println(turn(.west))
}
```
```output
turning north
turning west
```

## Tipi sum

Fare match su un tipo sum nomina i tipi delle varianti. Dentro un ramo il valore viene
ristretto a quel tipo:

```v
type Shape = Circle | Rect

struct Circle {
    radius f64
}

struct Rect {
    w f64
    h f64
}

fn area(s Shape) f64 {
    return match s {
        Circle {
            c := s
            3.14 * c.radius * c.radius
        }
        Rect { s.w * s.h }
    }
}

fn main() {
    println(area(Circle{radius: 2.0}))
    println(area(Rect{w: 2.0, h: 3.0}))
}
```
```output
12.56
6.0
```

Qui non c'è `else`, e il compilatore impone che ogni variante sia
coperta: un ramo mancante è un errore, e anche un `else` superfluo è un
errore.

## Option

Un valore opzionale fa match su `none`; tutto il resto va in `else`:

```v
fn maybe(n int) ?int {
    if n > 0 {
        return n
    }
    return none
}

fn main() {
    o := maybe(3)
    match o {
        none { println('none') }
        else { println('some value') }
    }
    if v := maybe(5) {
        println('unwrapped ${v}')
    } else {
        println('none')
    }
}
```
```output
some value
unwrapped 5
```

Dentro il ramo `else` `o` è ancora un `?int` - per usare il valore, scompattalo
con `if v := o { ... }` o `or`.

## Approfondimento

### Gli intervalli sono inclusivi e usano tre punti

`1...5` combacia da `1` a `5`. La forma esclusiva `1..5` è rifiutata:

```v ignore
fn main() {
    n := 3
    println(match n {
        1..5 { 'in' } // error: match only supports inclusive (`...`) ranges
        else { 'out' }
    })
}
```

Gli intervalli funzionano su `int` e `rune` (e costanti di quei tipi):

```v
fn classify(c rune) string {
    return match c {
        `a`...`z` { 'lower' }
        `A`...`Z` { 'upper' }
        `0`...`9` { 'digit' }
        else { 'other' }
    }
}

fn main() {
    for c in [`q`, `Q`, `5`, `!`] {
        println('${c} ${classify(c)}')
    }
}
```
```output
q lower
Q upper
5 digit
! other
```

### I match sugli enum non sono controllati, quelli sui tipi sum sì

Un `match` su un enum compila anche quando manca una variante. Se quella variante
compare a runtime, l'espressione produce un risultato indefinito - una stringa vuota
in un'esecuzione, un crash in un'altra. Elenca sempre ogni variante o aggiungi
`else`.

Un `match` su un tipo sum è controllato a tempo di compilazione, quindi l'abitudine
di sicurezza degli enum lì è superflua - e `else` è vietato una volta che tutto è
coperto.

### Gli array fanno match per contenuto

Un pattern può essere un array, e confronta elemento per elemento:

```v
fn main() {
    a := [1, 2]
    b := [1, 2]
    match a {
        b { println('same contents') }
        else { println('different') }
    }
    match [1, 2] {
        [1, 3] { println('wrong') }
        [1, 2] { println('right') }
        else { println('else') }
    }
}
```
```output
same contents
right
```

### Cosa non può essere un pattern

- Letterali di struct: `Point{x: 1, y: 2}` è un errore di sintassi in un ramo di match.
  Fai match su un campo, o usa `if`.
- Un valore dentro un option: `match o { 5 { ... } }` è rifiutato con
  `` match expression with Option type only checks against `none` ``. Scompatta
  prima.
- Rami `ok` / `err` per i result: V non ha tali pattern. Gestisci un `!T`
  con `or { ... }` o `!`.

## Errori comuni

| Errore | Cosa succede | Correzione |
|---|---|---|
| `1..5` in un ramo | `` match only supports inclusive (`...`) ranges `` | Scrivi `1...5` |
| Manca una variante enum senza `else` | Compila; risultato indefinito a runtime | Copri ogni variante o aggiungi `else` |
| Manca una variante del tipo sum | `` match must be exhaustive `` | Aggiungi il ramo |
| `else` su un match esaustivo di un tipo sum | `` match expression is exhaustive, `else` is unnecessary `` | Rimuovi `else` |
| Fare match su un option contro un valore | `` only checks against `none` `` | Scompatta con `if v := o` |
| `ok` / `err` in un match | `` undefined ident: `ok` `` | Usa `or { ... }` o `!` |
| `Point{x: 1}` come pattern | `` invalid expression: unexpected token `{` `` | Fai match su `p.x`, o usa `if` |

## Riferimento

| Pattern | Combacia con |
|---|---|
| `5` | Un valore esatto |
| `1, 2` | Uno qualsiasi di diversi valori |
| `1...5` | Un intervallo inclusivo |
| `'text'` | Una stringa |
| `.variant` | Una variante di enum |
| `Type { ... }` | Una variante di tipo sum, ristretta |
| `none` | Un option vuoto |
| `else` | Qualsiasi cosa non catturata sopra |
| `match true { cond { ... } }` | Condizioni booleane |

## Esercizi

1. Scrivi `fn season(month int) string` usando intervalli, con `else` per i mesi non validi.
2. Fai match su un `?string`: stampa `none` per il caso vuoto e scompatta il valore altrimenti.
3. Estendi `Shape` con una variante `Square` e gestiscila sia in `area` sia in un nuovo `match` che non ha `else`.

## Avanti

[Struct, Enum e Match](ch06-04-by-example-structs-and-enums.md)
