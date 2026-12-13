# Variablen und Veränderbarkeit

Eine Variable ist ein Name für einen Wert. V gibt Ihnen standardmäßig eine Art von Variable: eine unveränderliche. Wenn ein Name später auf einen neuen Wert zeigen soll, sagen Sie das mit `mut`. Diese eine Regel - unveränderlich, sofern nicht anders markiert - ist die Gewohnheit, die die Sprache verlangt, und der Compiler erzwingt sie.

## Die Grundlagen

`:=` deklariert eine Variable und gibt ihr ihren ersten Wert. Der Typ wird aus diesem Wert abgeleitet:

```v
fn main() {
    name := 'V'
    println(name)
}
```
```output
V
```

`name` ist ein `string`, weil `'V'` ein String-Literal ist.

## Standardmäßig unveränderlich

Der Versuch, ihn zu ändern, ist ein Kompilierfehler:

```v ignore
fn main() {
    name := 'V'
    name = 'Go' // error: `name` is immutable, declare it with `mut` to make it mutable
}
```

Die Meldung nennt die Variable und die Lösung. Fügen Sie `mut` hinzu, und die Zuweisung ist erlaubt:

```v
fn main() {
    mut name := 'V'
    name = 'Go'
    println(name)
}
```
```output
Go
```

`mut` ist kein Typ - `name` ist weiterhin ein `string`. Es ist eine Berechtigung, die zur Kompilierzeit geprüft wird, und zur Laufzeit kostet sie nichts.

## Zähler und zusammengesetzte Zuweisung

```v
fn main() {
    mut count := 0
    count = count + 1
    count++        // the same as count += 1
    count += 10
    println(count)
}
```
```output
12
```

## Deklaration und Zuweisung sind verschieden

`:=` deklariert einen Namen; `=` weist einem bereits existierenden Namen einen neuen Wert zu. Denselben Namen zweimal zu deklarieren ist ein Fehler, und V lässt auch keinen inneren Block einen äußeren Namen verdecken (shadowing):

```v ignore
fn main() {
    x := 1
    x := 2 // error: redefinition of `x`
}
```

```v ignore
fn main() {
    x := 1
    if x > 0 {
        x := 2 // error: redefinition of `x`
    }
}
```

Verwenden Sie einen anderen Namen oder weisen Sie mit `=` zu:

```v
fn main() {
    x := 1
    if x > 0 {
        y := 2
        println(y)
    }
    println(x)
}
```
```output
2
1
```

## Mehrere Variablen auf einmal

`:=` und `=` funktionieren mit mehreren Namen, was einen Tausch zu einer Zeile macht. Jeder Name, der sich ändern soll, braucht sein eigenes `mut`:

```v
fn main() {
    mut a, mut b := 1, 2
    println('${a} ${b}')
    a, b = b, a
    println('${a} ${b}')
}
```
```output
1 2
2 1
```

## Einen Wert verwerfen

`_` ist der Blank-Identifier: Er nimmt einen Wert an, den Sie nicht brauchen, meist einen von mehreren Rückgabewerten.

```v
fn min_max(a int, b int) (int, int) {
    if a < b {
        return a, b
    }
    return b, a
}

fn main() {
    _, high := min_max(3, 7)
    println(high)
}
```
```output
7
```

## Inferenz und explizite Konvertierung

Literale haben einen Standardtyp: `42` ist `int`, `3.14` ist `f64`, `'hi'` ist `string`, `true` ist `bool`. V konvertiert nie implizit zwischen ihnen - wenn Sie einen anderen Typ brauchen, konvertieren Sie explizit:

```v
fn main() {
    a := 42        // int
    b := f64(a)    // explicit conversion
    c := int(3.9)  // 3: conversion truncates
    println('${a} ${b} ${c}')
}
```
```output
42 42.0 3
```

`int` ist das Maschinenwort: 8 Bytes in einem 64-Bit-Build, 4 in einem 32-Bit-Build. Siehe [Datentypen](ch03-02-data-types.md) für jeden primitiven Typ.

## Konstanten

`const` benennt einen zur Kompilierzeit festen Wert. Konstanten werden außerhalb von Funktionen deklariert und sind nie veränderbar:

```v
const max_players = 8
const greeting = 'hello'

fn main() {
    println('${greeting}, up to ${max_players} players')
}
```
```output
hello, up to 8 players
```

## Tiefer gehen: was eine Variable enthält

Zuweisung verhält sich für zwei Gruppen von Typen unterschiedlich:

- **Werttypen** - `int`, `f64`, `bool`, `rune`, Structs, Arrays fester Größe: `b := a` kopiert den Wert. Eine Änderung an `b` kann `a` nicht ändern.
- **Referenzartige Typen** - `string`, Arrays, Maps, Channels: Die Variable ist ein kleiner Header, der auf geteilte Daten zeigt. `b := a` kopiert den Header, nicht die Daten, also sehen beide Namen denselben Puffer. Verwenden Sie `.clone()` für eine unabhängige Kopie.

```v
fn main() {
    mut a := [1, 2, 3]
    mut b := a          // the same buffer
    b[0] = 99
    println(a)          // [99, 2, 3]
    mut c := a.clone()  // an independent copy
    c[1] = 7
    println(a)          // [99, 2, 3]
    println(c)          // [99, 7, 3]
}
```
```output
[99, 2, 3]
[99, 2, 3]
[99, 7, 3]
```

Das zählt, wenn ein Array an eine Funktion übergeben oder in einem Struct gespeichert wird. Das vollständige Bild, inklusive wann V kopiert und wann es teilt, steht in [Kapitel 4: Ownership und Speicher](ch04-ownership-and-memory.md).

Eine unbenutzte Variable ist nur eine Warnung, aber die Warnung lohnt sich zu beheben - sie bedeutet meist einen Tippfehler:

```v
fn main() {
    unused := 1
}
```

Noch etwas, das Leute aus anderen Sprachen überrascht: Ganzzahlüberlauf läuft stillschweigend über, statt zu paniken. Das Maximum von `i64` plus eins ist das Minimum von `i64`.

## Häufige Fehler

| Fehler | Was der Compiler sagt | Lösung |
|---|---|---|
| Zuweisung an eine Nicht-`mut`-Variable | `` `x` is immutable, declare it with `mut` to make it mutable `` | `mut x := ...` schreiben |
| Einen Namen zweimal deklarieren | `` redefinition of `x` `` | Mit `=` zuweisen oder einen neuen Namen wählen |
| `int` und `f64` mischen | Ein Fehler über unpassende Typen | Explizit konvertieren: `f64(n)` |
| Erwarten, dass `:=` neu zuweist | `` redefinition of `x` `` | `=` verwenden |

## Übungen

1. Deklarieren Sie `mut score := 10`, addieren Sie 5, verdoppeln Sie es und geben Sie es aus.
2. Tauschen Sie zwei Zahlen in einer Anweisung ohne eine dritte Variable.
3. Sagen Sie voraus, was `println(int(2.9))` ausgibt, und prüfen Sie es dann.

## Weiter

[Datentypen](ch03-02-data-types.md)
