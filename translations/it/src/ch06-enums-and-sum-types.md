# Capitolo 6: Enum e Tipi Sum

Due tipi per "uno di un insieme fisso di cose". Un enum è uno di un insieme fisso
di costanti con nome - un colore, uno stato, una direzione. Un tipo sum è uno di un
insieme fisso di *tipi* - una forma che è o un cerchio o un rettangolo, un valore
che è o un int o una stringa. Entrambi sono tipi controllati, ed entrambi si accoppiano
naturalmente con `match`, il costrutto di pattern matching di V.

## Enum

Un enum dichiara un insieme di varianti. Ogni variante ha un valore intero, e
il compilatore controlla che un valore del tipo enum sia una di esse:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := Color.blue
    println(c)
    println(int(c))
    match c {
        .red { println('warm') }
        .green { println('cool') }
        .blue { println('cool') }
    }
}
```
```output
blue
2
cool
```

Dentro un ramo di `match`, `.red` è la scorciatoia per `Color.red`. Gli enum possono anche
portare valori espliciti (`ok = 200`), usare una base intera più stretta
(`enum Code as u8`), agire come bit flag con `@[flag]`, e convertirsi da e verso
`int`. Tutto questo è in [Enum](ch06-01-enums.md).

## Tipi sum

Un tipo sum nomina un'unione di tipi esistenti:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn area(s Shape) f64 {
    return match s {
        Circle { 3.14 * s.radius * s.radius }
        Rectangle { s.width * s.height }
    }
}

fn main() {
    println(area(Circle{radius: 5.0}))
    println(area(Rectangle{width: 10.0, height: 20.0}))
}
```
```output
78.5
200.0
```

Dentro un ramo `Circle`, il compilatore sa che `s` è un `Circle`, quindi
`s.radius` è legale. Quella restrizione è il punto: il match gestisce ogni
variante, e ogni ramo vede il tipo giusto. La storia completa, inclusi i controlli
`is` e i cast `as`, è in [Tipi Sum](ch06-02-sum-types.md).

## Pattern matching

`match` confronta un valore con dei rami ed esegue il primo che combacia. È
anche un'espressione, quindi può produrre un valore:

```v
fn describe(x ?int) string {
    if v := x {
        return 'value: ${v}'
    }
    return 'no value'
}

fn main() {
    println(describe(42))
    println(describe(none))
}
```
```output
value: 42
no value
```

`if v := x` scompatta un optional solo quando ha un valore - una di diverse
forme di pattern coperte in [Pattern Matching](ch06-03-pattern-matching.md).

## Approfondimento: l'esaustività non è uniforme

Un match su un tipo sum deve coprire ogni variante, o il compilatore lo rifiuta. Un
match su un enum *non* è controllato allo stesso modo: omettere una variante compila,
e il valore non gestito ricade su un risultato indefinito. Elenca sempre
ogni variante dell'enum, o aggiungi `else`. Questa asimmetria è facile da perdere e vale
la pena ricordarla; è dimostrata su
[Pattern Matching](ch06-03-pattern-matching.md).

## In questo capitolo

| Pagina | Cosa copre |
|---|---|
| [Enum](ch06-01-enums.md) | Varianti, valori, `from`, flag, tipi sottostanti |
| [Tipi Sum](ch06-02-sum-types.md) | Unioni di tipi, `is`, `as`, metodi, esaustività |
| [Pattern Matching](ch06-03-pattern-matching.md) | Forme di `match`, intervalli, option, guardie via `match true` |
| [Struct, Enum e Match](ch06-04-by-example-structs-and-enums.md) | |

## Errori comuni

| Errore | Cosa succede | Correzione |
|---|---|---|
| `match` su un enum senza `else` e con una variante mancante | Compila; il valore non gestito produce un risultato indefinito | Copri ogni variante o aggiungi `else` |
| `match` su un tipo sum senza `else` e con una variante mancante | `` match must be exhaustive `` | Aggiungi il ramo, o `else` |
| `s.radius` fuori da un ramo `Circle` | `` field `radius` does not exist ... in these sumtype `Shape` variants `` | Restringi prima con `match` o `is` |
| `Color(2)` cast da un int | `` casting numbers to enums, should be done inside `unsafe{}` blocks `` | Usa `Color.from(2)` |
| `match` su un option contro un valore | `` only checks against none `` | Scompatta prima: `if v := x { ... }` |

## Esercizi

1. Modella un semaforo come enum con un metodo `next()`, e fai match su di esso.
2. Definisci `type Expr = int | string` e scrivi `describe(e Expr) string`.
3. Scrivi un match su un enum che omette una variante, poi aggiungi `else` e spiega la differenza.

## Avanti

[Capitolo 7: Moduli e Pacchetti](ch07-modules-and-packages.md)
