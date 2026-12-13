# Structs definieren

Ein Struct gruppiert zusammengehörige Werte unter einem Namen. Es ist Vs Art, einen neuen Typ zu machen, der Daten trägt, und das ist die Form, die der Großteil der Daten eines Programms annimmt. Diese Seite behandelt die Deklaration selbst: Felder, Literale, Standardwerte, Update-Syntax und die Attribute, die ändern, wie ein Struct gebaut oder angeordnet wird.

## Die Grundlagen

Eine Deklaration listet Felder als `name type`:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 1, y: 2}
    println(p)
    println('${p.x}, ${p.y}')
}
```
```output
Point{
    x: 1
    y: 2
}
1, 2
```

Ein Literal kann auch positionell sein - Werte folgen der Deklarationsreihenfolge - und ein leeres Literal füllt jedes weggelassene Feld mit seinem Standardwert:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 1, y: 2}
    q := Point{3, 4}
    empty := Point{}
    println(p)
    println(q)
    println(empty)
}
```
```output
Point{
    x: 1
    y: 2
}
Point{
    x: 3
    y: 4
}
Point{
    x: 0
    y: 0
}
```

Positionelle Literale sind kompakt, aber sie brechen stillschweigend, wenn ein Feld umgeordnet oder eingefügt wird. Verwenden Sie benannte Felder für alles, was länger als ein Paar ist.

Felder sind standardmäßig unveränderlich, selbst durch eine `mut`-Variable. Um einem Feld zuzuweisen, muss das Feld selbst unter `mut:` (oder mit einem Inline-`mut`) deklariert sein, und die Variable muss `mut` sein:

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

## Standardwerte

Ein Feldstandardwert wird in der Deklaration geschrieben und gilt, wann immer ein Literal dieses Feld nicht setzt:

```v
struct Options {
mut:
    verbose bool   = true
    retries int    = 3
    label   string = 'default'
}

fn main() {
    o := Options{}
    println('${o.verbose} ${o.retries} ${o.label}')
    custom := Options{
        retries: 0
        label:   'custom'
    }
    println('${custom.verbose} ${custom.retries} ${custom.label}')
}
```
```output
true 3 default
true 0 custom
```

Ohne Standardwert bekommt ein Feld den Nullwert seines Typs: `0`, `false`, `''`, `[]int{}` und so weiter. Deshalb kompiliert `Point{}`, obwohl es kein Feld nennt.

## Pflichtfelder

`@[required]` nimmt diese Bequemlichkeit weg: Das Feld muss in jedem Literal gesetzt werden.

```v ignore
struct Request {
    id int @[required]
}

fn main() {
    r := Request{} // error: field `Request.id` must be initialized
}
```

```v
struct Request {
    id int @[required]
}

fn main() {
    r := Request{id: 1}
    println(r)
}
```
```output
Request{
    id: 1
}
```

## Verschachtelte Literale

Ein Feld, dessen Typ ein anderes Struct ist, wird mit einem anderen Literal gefüllt. Der innere Feldname steht links, der Wert rechts:

```v
struct Notes {
    count int
}

struct User {
    name  string
    notes Notes
}

fn main() {
    u := User{
        name:  'Ada'
        notes: Notes{
            count: 12
        }
    }
    println('${u.name} has ${u.notes.count} notes')
}
```
```output
Ada has 12 notes
```

`v fmt` richtet die Feldnamen eines Literals aus, deshalb zeigen die Beispiele die Doppelpunkte in einer Spalte.

## Struct-Update-Syntax

`...u` kopiert jedes Feld von `u` in das neue Literal, danach überschreiben die aufgeführten Felder, was Sie ändern wollen:

```v
struct User {
    name string
    age  int
}

fn birthday(u User) User {
    return User{
        ...u
        age: u.age + 1
    }
}

fn main() {
    u := User{name: 'Ada', age: 36}
    older := birthday(u)
    println(older)
}
```
```output
User{
    name: 'Ada'
    age: 37
}
```

Das ist Vs Ersatz für optionale Konstruktorargumente: Das Quell-Struct liefert die langweiligen Felder, und der Aufrufort nennt nur, was sich ändert.

## Abschließende Struct-Argumente

Ein mit `@[params]` markiertes Struct kann als abschließendes Literal übergeben werden, dessen Name und Klammern entfallen:

```v
@[params]
struct ButtonConfig {
    text  string
    width int = 70
}

fn make_button(c ButtonConfig) string {
    return '${c.text}:${c.width}'
}

fn main() {
    println(make_button(text: 'OK', width: 100))
    println(make_button())
}
```
```output
OK:100
:70
```

Ohne `@[params]` bräuchte der letzte Aufruf mindestens ein Feld: `make_button(text: '')`. So bekommt V benannte und optionale Argumente, ohne sie der Sprache hinzuzufügen.

## Referenzliterale und anonyme Structs

`&T{...}` baut einen Struct-Wert und liefert eine Referenz darauf; der Feldzugriff sieht gleich aus:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := &Point{x: 10, y: 20}
    println(p.x)
    println(typeof(p).name)
}
```
```output
10
&Point
```

Ein Struct braucht keinen Namen, wenn es einmalig verwendet wird, zum Beispiel als Parameter oder Feldtyp:

```v
fn describe(p struct {
    x int
    y int
}) string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := struct {
        x int
        y int
    }{
        x: 3
        y: 4
    }
    println(describe(p))
}
```
```output
(3, 4)
```

Sie sind bequem für einmalige Formen; sobald die Form wiederverwendet wird, geben Sie ihr einen Namen.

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

## Weiter

[Methoden](ch05-02-methods.md)
