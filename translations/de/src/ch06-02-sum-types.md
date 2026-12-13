# Sum Types

Ein Sum Type ist ein Typ, der genau einen aus einer festen Menge anderer Typen hält. Er ist Vs Antwort auf „dieser Wert ist entweder ein Kreis oder ein Rechteck", ohne auf ein Interface oder einen untypisierten Blob zurückzugreifen: Der Compiler kennt jede mögliche Variante, und ein `match` kann jede davon mit den richtigen Feldern behandeln.

## Die Grundlagen

Deklarieren Sie einen Sum Type mit `type Name = A | B | C`:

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
    c := Circle{radius: 5.0}
    r := Rectangle{width: 10.0, height: 20.0}
    println(area(c))
    println(area(r))
}
```
```output
78.5
200.0
```

Einen `Circle` zu übergeben, wo ein `Shape` erwartet wird, konvertiert implizit. Innerhalb des `Circle`-Zweigs engt der Compiler `s` auf `Circle` ein, daher ist `s.radius` zulässig. Die Konvertierung kann auch explizit sein: `Shape(c)`.

## `is` und `as`

`is` prüft die Variante, und innerhalb eines `if` engt es den Typ ein:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn describe(s Shape) string {
    if s is Circle {
        return 'circle with radius ${s.radius}'
    }
    return 'rectangle'
}

fn main() {
    println(describe(Circle{radius: 2.0}))
    println(describe(Rectangle{width: 1.0, height: 2.0}))
}
```
```output
circle with radius 2.0
rectangle
```

`as` konvertiert einen Sum-Wert zu einer Variante, wenn Sie bereits wissen, welche es ist:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn main() {
    s := Shape(Circle{radius: 2.0})
    if s is Circle {
        c := s as Circle
        println(c.radius)
    }
}
```
```output
2.0
```

Ein `as`-Cast auf die falsche Variante ist ein Laufzeit-Panic, kein Kompilierfehler. Der Panic lautet `as cast: cannot cast main.Rectangle to main.Circle`. Bevorzugen Sie `match` oder eine `is`-Prüfung.

## Mehrere Varianten in einem Zweig

Ein Zweig kann mehr als einen Typ auflisten, wenn sie gleich behandelt werden:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn kind(s Shape) string {
    return match s {
        Circle, Rectangle { 'shape' }
    }
}

fn main() {
    println(kind(Circle{radius: 1.0}))
    println(kind(Rectangle{width: 1.0, height: 2.0}))
}
```
```output
shape
shape
```

Der Zweig engt nicht auf eine einzelne Variante ein, daher können Sie darin keine variantenspezifischen Felder lesen.

## Methoden auf einem Sum Type

Methoden hängen am Sum Type wie an jedem anderen Typ, und jede matcht auf `self`:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn (s Shape) area() f64 {
    return match s {
        Circle { 3.14 * s.radius * s.radius }
        Rectangle { s.width * s.height }
    }
}

fn (s Shape) str() string {
    return match s {
        Circle { 'circle(${s.radius})' }
        Rectangle { 'rect(${s.width}x${s.height})' }
    }
}

fn main() {
    shapes := [Shape(Circle{radius: 1.0}), Shape(Rectangle{width: 2.0, height: 3.0})]
    for s in shapes {
        println('${s} area=${s.area()}')
    }
}
```
```output
circle(1.0) area=3.14
rect(2.0x3.0) area=6.0
```

## Primitive und Arrays als Varianten

Varianten müssen keine Structs sein - jeder Typ funktioniert, auch Primitive, Arrays und Referenzen:

```v
type Value = int | string | []int

fn show(v Value) string {
    return match v {
        int { 'int ${v}' }
        string { 'string ${v}' }
        []int { 'ints ${v}' }
    }
}

fn main() {
    println(show(1))
    println(show('hi'))
    println(show([1, 2]))
}
```
```output
int 1
string hi
ints [1, 2]
```

## Tiefer gehen

### Matches müssen vollständig sein

Jede Variante eines Sum Type muss in einem `match` erscheinen, sonst lehnt der Compiler ihn ab:

```v ignore
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width f64
}

fn area(s Shape) f64 {
    return match s {
        Circle { s.radius } // error: match must be exhaustive (add `Rectangle` or `else`)
    }
}
```

Sobald jede Variante abgedeckt ist, ist das Hinzufügen von `else` selbst ein Fehler: Der Compiler sagt, der Match sei vollständig, und `else` sei unnötig. Verwenden Sie `else` nur, solange eine Variante wirklich unbehandelt ist.

### Gleichheit und Ausgabe

Sum-Werte vergleichen sich mit `==` und `!=`, wenn ihre Payloads es tun, und geben als Sum Type aus, der die Variante umschließt:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn main() {
    a := Shape(Circle{radius: 1.0})
    b := Shape(Circle{radius: 1.0})
    c := Shape(Rectangle{width: 1.0, height: 2.0})
    println(a == b)
    println(a == c)
    println(a)
}
```
```output
true
false
Shape(Circle{
    radius: 1.0
})
```

### Eine `type`-Deklaration mit einem Typ ist ein eigener Typ

`type One = Circle` ist kein Alias: Es ist ein neuer benannter Typ, dessen einzige Variante `Circle` ist, und er gibt als `One(Circle{...})` aus.

### Sum Types können Referenzen halten

Eine Variante darf eine Referenz sein, was verhindert, dass eine rekursive Struktur ihre Kinder kopiert:

```v
type Node = &Leaf | &Branch

struct Leaf {
    value int
}

struct Branch {
    left  int
    right int
}

fn main() {
    l := &Leaf{value: 1}
    n := Node(l)
    println(n is &Leaf)
    println(match n {
        &Leaf { n.value }
        &Branch { n.left + n.right }
    })
}
```
```output
true
1
```

## Häufige Fehler

| Fehler | Was passiert | Lösung |
|---|---|---|
| Eine Variante in `match` fehlt | `` match must be exhaustive `` | Den Zweig oder `else` ergänzen |
| `else`, wenn alle Varianten abgedeckt sind | `` match expression is exhaustive, `else` is unnecessary `` | Das `else` entfernen |
| `s.radius` ohne Einengung | `` field `radius` does not exist ... in these sumtype `Shape` variants `` | Einen `Circle`-Zweig oder `if s is Circle` verwenden |
| `s as Circle` auf einem `Rectangle` | Laufzeit-Panic: `as cast: cannot cast ...` | Zuerst mit `is` prüfen oder `match` verwenden |
| `none` als Variante hinzufügen | `` named sum type cannot have none as its variant `` | `?Shape` für einen optionalen Sum Type verwenden |
| Dynamischen Dispatch eines Interfaces erwarten | Ein Sum Type ist eine geschlossene Menge konkreter Typen | Für offenen Polymorphismus ein Interface verwenden |

## Referenz

| Form | Bedeutung |
|---|---|
| `type S = A ...` | Einen Sum Type deklarieren; Varianten sind durch `|` getrennt |
| `S(a)` | Eine Variante zum Sum Type konvertieren |
| `match s { A { ... } B { ... } }` | Jede Variante behandeln, eingeengt |
| `s is A` | Die Variante prüfen; engt innerhalb von `if` ein |
| `s as A` | Zu einer Variante konvertieren; panikt bei falscher |

## Übungen

1. Definieren Sie `type Expr = int | string` und schreiben Sie dann `describe(e Expr) string` mit einem `match`.
2. Fügen Sie `Shape` eine `Square`-Variante und eine Methode `perimeter()` hinzu, die jede Variante behandelt.
3. Rufen Sie `as` einmal auf der falschen Variante auf, lesen Sie den Panic und schreiben Sie es dann mit `is` um.

## Weiter

[Pattern Matching](ch06-03-pattern-matching.md)
