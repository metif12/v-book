# Kapitel 6: Enums und Sum Types

Zwei Typen für „eines aus einer festen Menge von Dingen". Ein Enum ist eines aus einer festen Menge benannter Konstanten - eine Farbe, ein Zustand, eine Richtung. Ein Sum Type ist eines aus einer festen Menge von *Typen* - eine Form, die entweder ein Kreis oder ein Rechteck ist, ein Wert, der entweder ein int oder ein string ist. Beide sind geprüfte Typen, und beide passen natürlich zu `match`, Vs Konstrukt für Pattern Matching.

## Enums

Ein Enum deklariert eine Menge von Varianten. Jede Variante hat einen Ganzzahlwert, und der Compiler prüft, dass ein Wert des Enum-Typs eine von ihnen ist:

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

Innerhalb eines `match`-Zweigs ist `.red` die Kurzform für `Color.red`. Enums können außerdem explizite Werte tragen (`ok = 200`), eine schmalere Ganzzahlbasis nutzen (`enum Code as u8`), mit `@[flag]` als Bitflags dienen und nach `int` und zurück konvertieren. All das steht auf [Enums](ch06-01-enums.md).

## Sum Types

Ein Sum Type benennt eine Vereinigung bestehender Typen:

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

Innerhalb eines `Circle`-Zweigs weiß der Compiler, dass `s` ein `Circle` ist, daher ist `s.radius` zulässig. Diese Einengung ist der Punkt: Der Match behandelt jede Variante, und jeder Zweig sieht den richtigen Typ. Die vollständige Geschichte, inklusive `is`-Prüfungen und `as`-Casts, steht auf [Sum Types](ch06-02-sum-types.md).

## Pattern Matching

`match` vergleicht einen Wert mit Zweigen und führt den ersten passenden aus. Es ist auch ein Ausdruck, kann also einen Wert erzeugen:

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

`if v := x` entpackt ein Optional nur dann, wenn es einen Wert hat - eine von mehreren Musterformen, die in [Pattern Matching](ch06-03-pattern-matching.md) behandelt werden.

## Tiefer gehen: Vollständigkeit ist nicht einheitlich

Ein Match auf einem Sum Type muss jede Variante abdecken, sonst lehnt der Compiler ihn ab. Ein Match auf einem Enum wird *nicht* auf dieselbe Weise geprüft: Eine Variante wegzulassen kompiliert, und der nicht passende Wert fällt auf ein undefiniertes Ergebnis durch. Listen Sie immer jede Enum-Variante auf oder fügen Sie `else` hinzu. Diese Asymmetrie ist leicht zu übersehen und es lohnt sich, sie sich zu merken; sie wird in [Pattern Matching](ch06-03-pattern-matching.md) gezeigt.

## In diesem Kapitel

| Seite | Was sie abdeckt |
|---|---|
| [Enums](ch06-01-enums.md) | Varianten, Werte, `from`, Flags, zugrunde liegende Typen |
| [Sum Types](ch06-02-sum-types.md) | Vereinigungen von Typen, `is`, `as`, Methoden, Vollständigkeit |
| [Pattern Matching](ch06-03-pattern-matching.md) | `match`-Formen, Bereiche, Options, Guards über `match true` |
| [Structs, Enums und Match](ch06-04-by-example-structs-and-enums.md) | |

## Häufige Fehler

| Fehler | Was passiert | Lösung |
|---|---|---|
| `match` auf einem Enum ohne `else` und mit fehlender Variante | Kompiliert; der nicht passende Wert erzeugt ein undefiniertes Ergebnis | Jede Variante abdecken oder `else` ergänzen |
| `match` auf einem Sum Type ohne `else` und mit fehlender Variante | `` match must be exhaustive `` | Den Zweig oder `else` ergänzen |
| `s.radius` außerhalb eines `Circle`-Zweigs | `` field `radius` does not exist ... in these sumtype `Shape` variants `` | Zuerst mit `match` oder `is` einengen |
| `Color(2)` aus einem int casten | `` casting numbers to enums, should be done inside `unsafe{}` blocks `` | `Color.from(2)` verwenden |
| `match` auf einem Optional gegen einen Wert | `` only checks against none `` | Zuerst entpacken: `if v := x { ... }` |

## Übungen

1. Modellieren Sie eine Ampel als Enum mit einer `next()`-Methode und matchen Sie darauf.
2. Definieren Sie `type Expr = int | string` und schreiben Sie `describe(e Expr) string`.
3. Schreiben Sie einen Match auf einem Enum, der eine Variante auslässt, ergänzen Sie dann `else` und erklären Sie den Unterschied.

## Weiter

[Kapitel 7: Module und Pakete](ch07-modules-and-packages.md)
