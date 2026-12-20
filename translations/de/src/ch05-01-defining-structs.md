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

## Weiter

[Methoden](ch05-02-methods.md)
