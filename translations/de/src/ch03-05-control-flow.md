# Kontrollfluss

Programme entscheiden und wiederholen. V hat dafür drei Werkzeuge: `if`, `for` und `match` (das seine eigene Seite in [Enums und Sum Types](ch06-enums-and-sum-types.md) bekommt).

## If

Die Bedingung muss ein `bool` sein, geschweifte Klammern sind immer erforderlich, und die Klammern C-ähnlicher Sprachen sind optional:

```v
fn main() {
    age := 25
    if age >= 18 {
        println('Adult')
    } else if age >= 13 {
        println('Teenager')
    } else {
        println('Minor')
    }
}
```
```output
Adult
```

Es gibt keine Truthiness: `if 1 {` oder `if 'text' {` kompiliert nicht. Vergleichen Sie explizit - `if items.len > 0 {` statt `if items.len {`.

## If als Ausdruck

Ein `if` erzeugt einen Wert, es kann also eine Variable initialisieren oder in einem anderen Ausdruck stehen:

```v
fn main() {
    age := 25
    category := if age >= 18 { 'adult' } else { 'minor' }
    println(category)
    println(if age % 2 == 0 { 'even' } else { 'odd' })
}
```
```output
adult
odd
```

Beide Zweige müssen denselben Typ erzeugen.

## For

V hat ein einziges Schleifen-Schlüsselwort, `for`, mit mehreren Formen:

| Form | Iteriert über |
|---|---|
| `for {}` | für immer - mit `break` verlassen |
| `for i := 0; i < n; i++ {}` | C-Stil-Zähler |
| `for i in 0 .. n {}` | einen Bereich, `n` ausgeschlossen |
| `for x in arr {}` | Array-Werte |
| `for i, x in arr {}` | Array-Index und -Wert |
| `for k, v in m {}` | Map-Schlüssel und -Wert |

```v
fn main() {
    for i in 0 .. 3 {
        println(i)
    }
    fruits := ['apple', 'banana']
    for i, fruit in fruits {
        println('${i}: ${fruit}')
    }
    m := {'a': 1}
    for k, v in m {
        println('${k}=${v}')
    }
}
```
```output
0
1
2
0: apple
1: banana
a=1
```

`0 .. 3` ist `0, 1, 2`: Die Obergrenze ist nicht enthalten.

Die C-Stil-Form gibt es, wenn Sie einen Zähler brauchen, den Sie selbst kontrollieren:

```v
fn main() {
    for i := 0; i < 3; i++ {
        println(i)
    }
}
```
```output
0
1
2
```

## Break und continue

`break` verlässt die Schleife, `continue` springt zur nächsten Iteration:

```v
fn main() {
    nums := [1, 2, 3, 4, 5]
    mut total := 0
    for n in nums {
        if n == 4 {
            break
        }
        if n % 2 == 0 {
            continue
        }
        total += n
    }
    println(total)
}
```
```output
4
```

Das addiert 1 und 3 und stoppt dann bei 4: Die Summe ist 4.

Eine Endlosschleife mit `break` ist eine normale Art, „wiederholen bis" zu schreiben:

```v
fn main() {
    mut guard := 0
    for {
        guard++
        if guard == 2 {
            break
        }
    }
    println(guard)
}
```
```output
2
```

## Match

Ein `match` wählt einen Zweig nach Wert und wird bei Enums auf Vollständigkeit geprüft:

```v
fn main() {
    color := 'blue'
    match color {
        'red' { println('Red!') }
        'blue' { println('Blue!') }
        else { println('Other color') }
    }
}
```
```output
Blue!
```

Siehe [Pattern Matching](ch06-03-pattern-matching.md) für Bereiche, Typen und Sum Types in Mustern.

## Der `in`-Operator

`in` prüft Zugehörigkeit in einem Array oder Map-Schlüssel:

```v
fn main() {
    x := 3
    println(x in [1, 2, 3])
    ages := {'ada': 36}
    println('ada' in ages)
    println('bob' in ages)
}
```
```output
true
true
false
```

## Tiefer gehen

- Ein Bereich `a .. b` mit `a > b` läuft null Mal, was `for i in 0 .. n` sicher für `n == 0` macht.
- Die Iterationsreihenfolge von Maps ist nicht garantiert. Sortieren Sie die Schlüssel, wenn die Reihenfolge zählt.
- `for x in arr` kopiert jedes Element nach `x`. Um das Array selbst zu ändern, indizieren Sie es (`for i in 0 .. arr.len { ... arr[i] ... }`) oder verwenden Sie eine `mut`-Elementform - die Details stehen in [Collections](ch08-collections.md).

## Häufige Fehler

| Fehler | Warum | Lösung |
|---|---|---|
| `if x {` mit einer Zahl | V hat keine Truthiness | `if x != 0 {` |
| `if x = 1 {` | `=` weist zu; die Bedingung braucht ein bool | `if x == 1 {` |
| Erwarten, dass `0 .. 5` die 5 enthält | Das Ende ist exklusiv | `0 .. 6` verwenden |
| Sich auf Map-Reihenfolge verlassen | Die Iterationsreihenfolge kann sich ändern | Die Schlüssel sortieren |

## Übungen

1. Geben Sie die geraden Zahlen von 0 bis 20 mit einer Bereichsschleife aus.
2. Finden Sie die erste Zahl in einem Array, die durch 7 teilbar ist, mit `break`.
3. Schreiben Sie eine C-Stil-Schleife in eine Bereichsschleife um und erklären Sie, wann die C-Stil-Form noch nötig ist.

## Weiter

[Kapitel 4: Ownership und Speicher](ch04-ownership-and-memory.md)
