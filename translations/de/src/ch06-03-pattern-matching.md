# Pattern Matching

`match` ist Vs mehrwegige Verzweigung. Es vergleicht einen Wert mit einer Liste von Mustern, führt den ersten passenden Zweig aus und ist - anders als ein `switch` in vielen Sprachen - ein Ausdruck, die ganze Konstruktion kann also einen Wert erzeugen. Es funktioniert auf Zahlen, Strings, Runes, Enums, Options und Sum Types, was es zum natürlichen Begleiter von [Kapitel 6](ch06-enums-and-sum-types.md) macht.

## Die Grundlagen

Jeder Zweig ist ein Muster gefolgt von einem Block. `else` fängt, was kein Muster getroffen hat:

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

Kommas listen mehrere Werte für einen Zweig, und `a...b` ist ein inklusiver Bereich: `3...5` trifft `3`, `4` und `5`. Der `else`-Zweig fängt Werte, die die Muster nicht abdecken - ohne ihn erzeugt ein nicht passender `int` stillschweigend den Nullwert.

Dieselbe Form funktioniert auf Strings, und der letzte Ausdruck des passenden Zweigs ist der Wert des ganzen `match`:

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

## Auf Bedingungen matchen

`true` zu matchen verwandelt `match` in eine `if - else if - else`-Kette:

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

Das ist die idiomatische Art, bewachte Zweige zu schreiben - eine Bedingung pro Zweig, in Prioritätsreihenfolge.

## Enums

Bei einem Enum ist `.variant` die Kurzform für `Enum.variant`, und die Zweige lesen sich wie eine Zustandsmaschine:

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

## Sum Types

Einen Sum Type zu matchen benennt die Variantentypen. Innerhalb eines Zweigs ist der Wert auf diesen Typ eingeengt:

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

Hier gibt es kein `else`, und der Compiler erzwingt, dass jede Variante abgedeckt ist: Ein fehlender Zweig ist ein Fehler, und ein unnötiges `else` ist ebenfalls ein Fehler.

## Options

Ein optionaler Wert matcht auf `none`; alles andere geht zu `else`:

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

Innerhalb des `else`-Zweigs ist `o` weiterhin ein `?int` - um den Wert zu nutzen, entpacken Sie ihn mit `if v := o { ... }` oder `or`.

## Tiefer gehen

### Bereiche sind inklusiv und verwenden drei Punkte

`1...5` trifft `1` bis `5`. Die exklusive Form `1..5` wird abgelehnt:

```v ignore
fn main() {
    n := 3
    println(match n {
        1..5 { 'in' } // error: match only supports inclusive (`...`) ranges
        else { 'out' }
    })
}
```

Bereiche funktionieren auf `int` und `rune` (und Konstanten dieser Typen):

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

### Enum-Matches werden nicht geprüft, Sum-Type-Matches schon

Ein `match` auf einem Enum kompiliert auch dann, wenn eine Variante fehlt. Taucht diese Variante zur Laufzeit auf, erzeugt der Ausdruck ein undefiniertes Ergebnis - in einem Lauf einen leeren String, in einem anderen einen Absturz. Listen Sie immer jede Variante auf oder fügen Sie `else` hinzu.

Ein `match` auf einem Sum Type wird zur Kompilierzeit geprüft, daher ist die sichere Gewohnheit von Enums dort unnötig - und `else` ist verboten, sobald alles abgedeckt ist.

### Arrays matchen auf ihren Inhalt

Ein Muster kann ein Array sein, und es vergleicht Element für Element:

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

### Was kein Muster sein kann

- Struct-Literale: `Point{x: 1, y: 2}` ist ein Syntaxfehler in einem Match-Zweig. Matchen Sie stattdessen ein Feld oder verwenden Sie `if`.
- Ein Wert innerhalb eines Optionals: `match o { 5 { ... } }` wird abgelehnt mit `` match expression with Option type only checks against `none` ``. Entpacken Sie zuerst.
- `ok` / `err`-Zweige für Results: V hat keine solchen Muster. Behandeln Sie ein `!T` mit `or { ... }` oder `!`.

## Häufige Fehler

| Fehler | Was passiert | Lösung |
|---|---|---|
| `1..5` in einem Zweig | `` match only supports inclusive (`...`) ranges `` | `1...5` schreiben |
| Enum-Variante fehlt ohne `else` | Kompiliert; undefiniertes Ergebnis zur Laufzeit | Jede Variante abdecken oder `else` ergänzen |
| Sum-Type-Variante fehlt | `` match must be exhaustive `` | Den Zweig ergänzen |
| `else` bei einem vollständigen Sum-Type-Match | `` match expression is exhaustive, `else` is unnecessary `` | `else` entfernen |
| Ein Optional gegen einen Wert matchen | `` only checks against `none` `` | Mit `if v := o` entpacken |
| `ok` / `err` in einem Match | `` undefined ident: `ok` `` | `or { ... }` oder `!` verwenden |
| `Point{x: 1}` als Muster | `` invalid expression: unexpected token `{` `` | `p.x` matchen oder `if` verwenden |

## Referenz

| Muster | Trifft |
|---|---|
| `5` | Einen exakten Wert |
| `1, 2` | Einen von mehreren Werten |
| `1...5` | Einen inklusiven Bereich |
| `'text'` | Einen String |
| `.variant` | Eine Enum-Variante |
| `Type { ... }` | Eine Sum-Type-Variante, eingeengt |
| `none` | Ein leeres Optional |
| `else` | Alles, was oben nicht getroffen wurde |
| `match true { cond { ... } }` | Boolesche Bedingungen |

## Übungen

1. Schreiben Sie `fn season(month int) string` mit Bereichen und `else` für ungültige Monate.
2. Matchen Sie ein `?string`: Geben Sie `none` für den leeren Fall aus und entpacken Sie sonst den Wert.
3. Erweitern Sie `Shape` um eine `Square`-Variante und behandeln Sie sie sowohl in `area` als auch in einem neuen `match` ohne `else`.

## Weiter

[Structs, Enums und Match](ch06-04-by-example-structs-and-enums.md)
