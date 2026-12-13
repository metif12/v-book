# Methoden

Eine Methode ist eine Funktion mit einem Receiver: dem Wert, auf dem sie aufgerufen wird. Der Receiver wird in Klammern vor dem Namen geschrieben:

```v
struct Point {
    x int
    y int
}

fn (p Point) str() string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := Point{x: 10, y: 20}
    println(p.str())
    println(p)
    println('p = ${p}')
}
```
```output
(10, 20)
(10, 20)
p = (10, 20)
```

`str()` ist besonders: `println` und String-Interpolation rufen es auf, wenn ein Typ es definiert, deshalb gibt das Struct `(10, 20)` aus statt seiner rohen Felder.

## Wert-Receiver arbeiten auf einer Kopie

Ein Receiver ohne `mut` ist eine Kopie des Werts. Die Methode kann ihn lesen, und ihn zu ändern würde nur die Kopie ändern:

```v
struct Counter {
mut:
    n int
}

fn (c Counter) peek() int {
    return c.n
}

fn (mut c Counter) inc() {
    c.n++
}

fn main() {
    mut c := Counter{n: 1}
    c.inc()
    println(c.peek())
    println(c.n)
}
```
```output
2
2
```

`inc` hat einen `mut`-Receiver: Er ändert das Original, und die Variable muss am Aufrufort als `mut` deklariert sein. `peek` kann nichts ändern.

## Pointer-Receiver

`&T` als Receiver übergibt die Adresse statt des Werts - nützlich für große Structs, die Sie nur lesen wollen:

```v
struct Point {
    x int
    y int
}

fn (p &Point) shifted(dx int) Point {
    return Point{x: p.x + dx, y: p.y}
}

fn main() {
    p := Point{x: 10, y: 20}
    println(p.shifted(5))
}
```
```output
Point{
    x: 15
    y: 20
}
```

## Methoden auf Aliasen

Auch ein Typalias kann Methoden haben, so fügt man einem Primitiv Verhalten hinzu:

```v
type Celsius = f64

fn (c Celsius) fahrenheit() f64 {
    return f64(c) * 9.0 / 5.0 + 32.0
}

fn main() {
    println(Celsius(100).fahrenheit())
}
```
```output
212.0
```

Der Cast `f64(c)` ist nötig: Ein Alias ist ein eigener Typ, und V konvertiert explizit.

## Verkettung

Eine Methode, die einen Wert zurückgibt, lässt sich verketten:

```v
struct Vec {
    x int
    y int
}

fn (v Vec) add(o Vec) Vec {
    return Vec{x: v.x + o.x, y: v.y + o.y}
}

fn main() {
    a := Vec{x: 1, y: 2}
    b := Vec{x: 3, y: 4}
    println(a.add(b).add(a))
}
```
```output
Vec{
    x: 5
    y: 8
}
```

## Tiefer gehen

- Methoden leben im Namensraum des Typs: `Point.str` und `Vec.str` kollidieren nicht, aber Sie können einen Namen auf demselben Typ nicht mit verschiedenen Parametertypen überladen.
- Ein `mut`-Receiver wird per Referenz übergeben - dieselbe Regel wie bei `mut`-Funktionsargumenten ([Funktionen](ch03-03-functions.md)).
- Interface-Methodensätze bestehen aus Methoden, daher „implementiert" ein Typ ein Interface, indem er die richtigen Methoden hat (siehe [Fortgeschrittene Merkmale](ch17-advanced-features.md)).

## Häufige Fehler

| Fehler | Was passiert | Lösung |
|---|---|---|
| Eine `mut`-Methode auf einem Nicht-`mut`-Wert aufrufen | Kompilierfehler | Die Variable `mut` deklarieren |
| Erwarten, dass ein Wert-Receiver mutiert | Er ändert eine Kopie | Einen `mut`-Receiver verwenden |
| `fn str() string` ohne Receiver | Es ist eine einfache Funktion, keine Methode | `(p Point)` ergänzen |
| Den Receiver-Typ vergessen | Kompilierfehler | Den Receiver explizit schreiben |

## Übungen

1. Geben Sie einem `Rectangle`-Struct die Methoden `area()` und `scale(factor int)`.
2. Definieren Sie `str()` auf einem `Money`-Struct, sodass es als `12.50 USD` ausgegeben wird.
3. Fügen Sie einen `Celsius`-Alias und die Methoden `fahrenheit()` und `kelvin()` hinzu.

## Weiter

[Eingebettete Structs](ch05-03-embedded-structs.md)
