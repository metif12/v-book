# Funktionen

Eine Funktion ist ein benanntes Stück Arbeit: Geben Sie ihr einen Namen, die Werte, die sie braucht (Parameter), und das, was sie zurückgibt (der Rückgabetyp). V hat einfache Funktionen und Methoden auf Typen - diese Seite behandelt einfache Funktionen; Methoden stehen in [Structs](ch05-structs.md).

## Deklarieren und aufrufen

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

Die Signatur von links nach rechts gelesen: `fn`, der Name, die Parameter als `name type`-Paare, dann der Rückgabetyp. `main` ist besonders: Sie nimmt keine Parameter und gibt nichts zurück.

## Parameter sind unveränderlich

Wie jede Variable ist ein Parameter schreibgeschützt, sofern nicht anders deklariert:

```v ignore
fn inc(x int) {
    x++ // error: `x` is immutable
}
```

`mut` ist nur für Arrays, Interfaces, Maps, Pointer und Structs erlaubt. Für eine Zahl geben Sie stattdessen den neuen Wert zurück:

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

Wenn das Argument ein Struct oder ein Array ist, erlaubt `mut` der Funktion, den Wert des Aufrufers zu ändern - das wird in [Ownership und Speicher](ch04-ownership-and-memory.md) behandelt.

## Werte zurückgeben

Eine Funktion kann nichts, einen Wert oder mehrere zurückgeben:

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

`(int, int)` ist ein Tupel von Rückgabetypen. Am Aufrufort können Sie alle entpacken oder einen mit `_` verwerfen:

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

`return` beendet die Funktion außerdem vorzeitig, was oft klarer ist als Verschachtelung:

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

## Variadische Funktionen

Ein als `...T` geschriebener Parameter akzeptiert beliebig viele Argumente vom Typ `T`, gebunden als Array:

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

## Funktionen werden gehoisted

Eine Funktion kann vor der Zeile aufgerufen werden, die sie deklariert:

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

## Funktionen als Werte

Der Typ einer Funktion wird `fn (int) int` geschrieben - Parameter in Klammern, dann der Rückgabetyp. Damit sind Funktionen wie jeder andere Wert weitergebbar:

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

Anonyme Funktionen, geschrieben mit `fn (...) { ... }`, werden ausführlicher in [Funktionale Merkmale](ch13-functional-features.md) behandelt.

## Rekursion

Eine Funktion darf sich selbst aufrufen; der Basisfall beendet sie:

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

## Funktionen, die scheitern können

Ein Rückgabetyp `?T` bedeutet „ein Wert oder nichts", und `!T` bedeutet „ein Wert oder ein Fehler". Der Aufrufer muss den Fehlschlag behandeln, bevor er den Wert verwendet:

```v ignore
fn parse_port(s string) !int {
    n := s.int()
    if n < 1 || n > 65535 {
        return error('not a port: ${s}')
    }
    return n
}
```

Das ist das Thema von [Fehlerbehandlung](ch09-error-handling.md).

## Tiefer gehen

- Funktionen haben keine Standardwerte für Parameter, und V kennt keine Überladung: Jeder Name wird einmal deklariert.
- Alles, was innerhalb einer Funktion deklariert wird, ist lokal zu ihr; nichts entweicht außer über den Rückgabewert (oder ein `mut`-Argument).
- `@[inline]` bittet den Compiler, eine kleine Funktion zu inlinen - ein Hinweis für heiße Pfade, behandelt in [Performance](ch22-performance-and-benchmarking.md).

## Häufige Fehler

| Fehler | Was passiert | Lösung |
|---|---|---|
| `mut` an einem `int`-Parameter | Kompilierfehler: veränderliche Argumente sind nur für Arrays, Interfaces, Maps, Pointer, Structs oder deren Aliase erlaubt | Den neuen Wert zurückgeben |
| Einen Parameter ändern | Kompilierfehler: Er ist unveränderlich | Als `mut` deklarieren (Structs/Arrays) oder einen Wert zurückgeben |
| Den Rückgabetyp vergessen | Die Funktion kann keinen Wert zurückgeben | `int`, `string`, ... nach den Parametern ergänzen |
| Zwei Funktionen mit demselben Namen | Kompilierfehler | Eine umbenennen |

## Übungen

1. Schreiben Sie `max(a int, b int) int`, ohne eine eingebaute Funktion zu verwenden.
2. Schreiben Sie `count_vowels(s string) int` und geben Sie es für `'naïve'` aus.
3. Schreiben Sie ein rekursives `fib(n int) int` und vergleichen Sie `fib(10)` mit einer iterativen Version.

## Weiter

[Kommentare](ch03-04-comments.md)
