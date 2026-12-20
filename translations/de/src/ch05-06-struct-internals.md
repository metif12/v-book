# Struct Internals

## Ausgeben und Vergleichen

`println` gibt ein Struct Feld für Feld aus, und zwei Structs desselben Typs vergleichen sich mit `==`:

```v
struct Point {
    x int
    y int
}

fn main() {
    a := Point{x: 1, y: 2}
    b := Point{x: 1, y: 2}
    println(a)
    println(a == b)
    println(a == Point{x: 1, y: 3})
}
```
```output
Point{
    x: 1
    y: 2
}
true
false
```

Ein Struct mit einer `str()`-Methode gibt stattdessen durch sie aus - siehe [Methoden](ch05-02-methods.md).

## Tiefer gehen

### Eine Struct-Zuweisung kopiert die Felder, nicht die Daten dahinter

Structs sind Werttypen: `b := a` kopiert jedes Feld. Bei skalaren Feldern ist das eine vollständige Kopie, aber Array-, Map- und String-Felder sind Header, die auf geteilte Daten zeigen, daher aliasiert die Kopie denselben Puffer:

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
    println(h2.inner.n)
    println(h2.items)
}
```
```output
1
[99, 2]
99
[99, 2]
```

`h.inner.n` bleibt `1`, aber `h.items` ändert sich ebenfalls. Klonen Sie das Array-Feld, wenn die Kopie unabhängig sein muss: `h2.items = h.items.clone()`.

### Layout und Attribute

Struct-Felder werden für die Ausrichtung aufgefüllt, was meist gewollt ist und gelegentlich vermieden werden muss, wenn das Struct nach C hinüberreicht:

```v
@[packed]
struct Packed {
    a u8
    b u32
}

struct Unpacked {
    a u8
    b u32
}

fn main() {
    println(sizeof(Packed))
    println(sizeof(Unpacked))
}
```
```output
5
8
```

`@[packed]` entfernt die Auffüllung (hier `5` Bytes statt `8`). Verwenden Sie es für Binärformate und C-Interop, wo das Layout Teil des Vertrags ist.

Ein Ein-Byte-Feld schreibt man `u8`: `byte` ist in aktuellem V kein Typ, daher scheitert `b byte` mit einem Fehler über einen unbekannten Typ.

Ein Feldname darf ein Schlüsselwort wie `type` sein - in Feldposition wird es akzeptiert:

```v
struct Employee {
    type string
    name string
}

fn main() {
    e := Employee{
        type: 'FTE'
        name: 'John'
    }
    println(e.type)
}
```
```output
FTE
```

### `@[noinit]`

`@[noinit]` an einem Struct blockiert jedes Literal von außerhalb seines Moduls, sodass der einzige Weg zu einem Wert eine Factory-Funktion ist. So erzwingt eine Bibliothek eine Invariante während der Konstruktion:

```v ignore
// in module sample
@[noinit]
pub struct Info {
pub:
    data string
}

pub fn new_info(data string) Info {
    return Info{data: data}
}

// in another module
import sample

fn main() {
    // info := sample.Info{data: 'x'} // error: declared with @[noinit]
    info := sample.new_info('x')
    println(info.data)
}
```

## Häufige Fehler

| Fehler | Was passiert | Lösung |
|---|---|---|
| `p.x = 5` auf einem als `x int` deklarierten Feld | `` field `x` of struct `Point` is immutable `` | Das Feld unter `mut:` deklarieren und die Variable `mut` |
| Ein mit `@[required]` markiertes Feld fehlt | `` field `Request.id` must be initialized `` | Es im Literal setzen |
| Positionelles Literal nach Umordnung der Felder | Werte landen in den falschen Feldern, oder ein Typfehler | Benannte Felder verwenden |
| Annehmen, eine Struct-Kopie kopiere Arrays tief | Beide Kopien teilen den Array-Puffer | Das Feld explizit klonen |
| Eine `@[params]`-Funktion ohne Felder aufrufen | Funktioniert nur mit `@[params]`; sonst `` expected 1 argument, but got 0 `` | Das Attribut ergänzen oder ein Feld übergeben |
| Annehmen, `@[packed]` sei kostenlos | Das Layout ist exakt die Feldgrößen, ohne Ausrichtungsauffüllung | Nur für layoutabhängige Daten verwenden |

## Referenz

| Form | Bedeutung |
|---|---|
| `T{field: value}` | Benanntes Literal |
| `T{value1, value2}` | Positionelles Literal, Deklarationsreihenfolge |
| `T{}` | Jedes Feld auf seinen Standard- oder Nullwert gesetzt |
| `&T{...}` | Eine Referenz auf einen Struct-Wert; der Ausdruck hat den Typ `&T` |
| `...other` | Jedes Feld von `other` kopieren, dann überschreiben |
| `@[required]` | Feld muss in jedem Literal gesetzt werden |
| `@[params]` | Abschließendes Struct-Argument darf entfallen |
| `@[noinit]` | Keine Literale außerhalb des deklarierenden Moduls |
| `@[packed]` | Keine Auffüllung zwischen Feldern |
| `struct { ... }` | Anonymer Struct-Typ |

## Übungen

1. Modellieren Sie ein Rechteck mit `width` und `height`, geben Sie ihm einen Standardwert `1` und geben Sie zwei Instanzen aus, die sich in einem Feld unterscheiden.
2. Schreiben Sie `fn birthday(u User) User` mit Update-Syntax und geben Sie dann den alten und den neuen Benutzer aus.
3. Markieren Sie ein Feld mit `@[required]`, bestätigen Sie, dass das leere Literal scheitert, und bauen Sie dann ein gültiges.

## Next

[Kapitel 6: Enums und Sum Types](ch06-enums-and-sum-types.md)
