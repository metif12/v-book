# Kapitel 5: Structs

Ein Struct ist eine benannte Gruppe von Feldern: ein neuer Typ, gebaut aus bestehenden. So modelliert V einen Punkt, einen Benutzer, eine Konfiguration oder einen Baumknoten, und das ist die Form, die der Großteil der Daten eines Programms annimmt. V hat keine Klassen - Structs halten die Daten, und Methoden sind Funktionen, die an einen Typ gehängt werden - daher deckt dieses Kapitel die ganze Objektgeschichte ab: Structs definieren, ihnen Methoden geben, sie durch Einbetten zusammensetzen und kontrollieren, was andere Module sehen dürfen.

## Die Grundlagen

Eine Struct-Deklaration listet Felder als `name type`, und ein Struct-Literal füllt sie nach Namen:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 10, y: 20}
    println('(${p.x}, ${p.y})')
    println(p)
}
```
```output
(10, 20)
Point{
    x: 10
    y: 20
}
```

Felder werden mit einem Punkt gelesen. Es gibt auch eine positionelle Form, `Point{10, 20}`, die der Deklarationsreihenfolge folgt - nützlich für kurze Typen, riskant, sobald sich die Reihenfolge ändert.

Struct-Felder sind standardmäßig unveränderlich, und die Variable, die das Struct hält, ebenfalls. Ein Feld zu ändern verlangt `mut` an beiden Stellen:

```v
struct Counter {
mut:
    value int
}

fn main() {
    mut c := Counter{value: 1}
    c.value++
    println(c.value)
}
```
```output
2
```

`mut:` ist ein Abschnittsheader: Jedes Feld darunter ist auf einer `mut`-Instanz veränderlich. `pub:`, `pub mut:` und Inline-Formen wie `pub mut d int` kontrollieren die Sichtbarkeit und werden in [Zugriffsmodifikatoren](ch05-04-access-modifiers.md) behandelt.

## Methoden

Eine Methode ist eine Funktion, deren erster Parameter ihr Receiver ist:

```v
struct Point {
    x int
    y int
}

fn (p Point) distance_sq() int {
    return p.x * p.x + p.y * p.y
}

fn (p Point) str() string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := Point{x: 3, y: 4}
    println(p.distance_sq())
    println(p)
}
```
```output
25
(3, 4)
```

Ein Wert-Receiver arbeitet auf einer Kopie; ein `mut`-Receiver kann das Original ändern. `str()` ist besonders: `println` und String-Interpolation rufen es auf, deshalb gibt `p` `(3, 4)` aus statt des standardmäßigen Feld-Dumps. Die Details, inklusive Pointer-Receivern, stehen in [Methoden](ch05-02-methods.md).

## Eingebettete Structs

Einbetten legt ein Struct ohne Feldnamen in ein anderes. Die Felder und Methoden des inneren Typs werden an den äußeren hochgezogen:

```v
struct Point {
    x int
    y int
}

struct Circle {
    Point
    radius f64
}

fn main() {
    c := Circle{
        Point: Point{x: 0, y: 0}
        radius: 5.0
    }
    println('(${c.x}, ${c.y}) r=${c.radius}')
}
```
```output
(0, 0) r=5.0
```

Das ist Komposition, keine Vererbung: Es gibt keinen virtuellen Dispatch, und ein `Circle` ist kein `Point`. Siehe [Eingebettete Structs](ch05-03-embedded-structs.md).

## Zugriffsmodifikatoren

Felder sind standardmäßig privat zu ihrem Modul. `pub` macht ein Feld aus anderen Modulen lesbar, und `pub mut` macht es lesbar, aber weiterhin nur innerhalb des Elternmoduls beschreibbar:

```v
struct User {
    name string
pub:
    age int
pub mut:
    email string
}

fn main() {
    mut u := User{name: 'Alice', age: 30, email: 'a@example.com'}
    u.email = 'b@example.com'
    println('${u.name} ${u.age} ${u.email}')
}
```
```output
Alice 30 b@example.com
```

Die vollständige Matrix, plus Sichtbarkeit von Methoden und Deklarationen, steht in [Zugriffsmodifikatoren](ch05-04-access-modifiers.md).

## Tiefer gehen: eine Struct-Kopie ist flach

Ein Struct zuzuweisen kopiert seine Felder. Skalare Felder werden vollständig kopiert, aber Array-, Map- und String-Felder sind Header, die auf geteilte Daten zeigen, daher teilt die Kopie diese Daten:

```v
struct Inner {
mut:
    n int
}

struct Holder {
mut:
    inner Inner
    items []int
}

fn main() {
    mut h := Holder{
        inner: Inner{n: 1}
        items: [1, 2]
    }
    mut h2 := h
    h2.inner.n = 99
    h2.items[0] = 99
    println(h.inner.n)
    println(h.items)
}
```
```output
1
[99, 2]
```

`h.inner.n` bleibt `1` (das innere Struct wurde kopiert), während sich `h.items` ändert (der Array-Puffer wird geteilt). Das ist dieselbe Wert-gegen-Referenz-Teilung wie bei einfachen Variablen, beschrieben in [Variablen und Veränderbarkeit](ch03-01-variables.md).

Struct-Deklarationen akzeptieren außerdem Attribute, die ändern, wie Literale gebaut oder wie der Typ im Speicher angeordnet wird. Die häufigsten sind `@[required]` (ein Feld muss in jedem Literal gesetzt werden), `@[params]` (ein abschließendes Struct-Argument darf weggelassen werden), `@[noinit]` (der Typ kann außerhalb seines Moduls nicht konstruiert werden) und `@[packed]` (keine Auffüllung zwischen Feldern, für C-Interop). Jedes wird in [Structs definieren](ch05-01-defining-structs.md) gezeigt.

## In diesem Kapitel

| Seite | Was sie abdeckt |
|---|---|
| [Structs definieren](ch05-01-defining-structs.md) | Deklarationen, Literale, Standardwerte, Update-Syntax, Attribute |
| [Methoden](ch05-02-methods.md) | Receiver, `str()`, Pointer-Receiver, Verkettung |
| [Eingebettete Structs](ch05-03-embedded-structs.md) | Feld- und Methoden-Promotion, Namenskonflikte |
| [Zugriffsmodifikatoren](ch05-04-access-modifiers.md) | `pub`, `mut`, `pub mut`, Modulgrenzen |
| [Struct Internals](ch05-06-struct-internals.md) | |

## Häufige Fehler

| Fehler | Was passiert | Lösung |
|---|---|---|
| `p.x = 5` auf einem als `x int` deklarierten Feld | `` field `x` of struct `Point` is immutable `` | Das Feld unter `mut:` deklarieren und die Variable `mut` |
| Ein Feld durch eine Nicht-`mut`-Variable ändern | Die Variable ist unveränderlich | `mut p := ...` schreiben |
| Annehmen, eine Struct-Kopie kopiere Arrays tief | Beide Kopien teilen den Array-Puffer | Das Feld klonen: `h2.items = h.items.clone()` |
| Einbetten als Vererbung behandeln | Ein `Circle` wird nicht akzeptiert, wo `Point` erwartet wird | `c.Point` übergeben oder ein Interface verwenden |
| Positionelles Literal nach Umordnung der Felder | Werte landen in den falschen Feldern, oder ein Typfehler | Benannte Felder verwenden: `Point{x: 1, y: 2}` |

## Übungen

1. Modellieren Sie ein `Book` mit `title`, `author` und einem Feld `tags []string` und geben Sie es dann mit einer `str()`-Methode aus.
2. Geben Sie einem `Counter`-Struct eine Methode `increment()` mit `mut`-Receiver und rufen Sie sie dreimal auf.
3. Betten Sie ein `Timestamp`-Struct in eine `Note` ein und rufen Sie dann die hochgezogene Methode über die `Note` auf.

## Weiter

[Kapitel 6: Enums und Sum Types](ch06-enums-and-sum-types.md)
