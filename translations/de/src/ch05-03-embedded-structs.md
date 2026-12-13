# Eingebettete Structs

Einbetten legt ein Struct ohne Feldnamen in ein anderes. Die Felder und Methoden des inneren Structs werden an das äußere hochgezogen, so drückt V „hat ein"-Beziehungen ohne Vererbung aus: Ein `Circle` hat ein `Point` und einen Radius und kann die Felder des Punktes direkt verwenden.

## Einen Wert einbetten

Schreiben Sie den Typnamen allein in eine Zeile innerhalb des äußeren Structs:

```v
struct Name {
    first string
    last  string
}

struct Person {
    Name
    age int
}

fn main() {
    p := Person{
        Name: Name{
            first: 'Ada'
            last:  'Lovelace'
        }
        age:   36
    }
    // Promoted fields: they are read as if they were declared on Person.
    println('${p.first} ${p.last}, ${p.age}')
    println(p.Name.first)
}
```
```output
Ada Lovelace, 36
Ada
```

Das eingebettete Feld behält seinen Typnamen, daher ist `p.Name.first` immer als explizite Form verfügbar. Die Promotion ist es, die `p.first` erlaubt.

## Hochgezogene Felder initialisieren

Ein Literal darf die hochgezogenen Namen direkt setzen, statt das innere Struct von Hand zu bauen:

```v
struct Name {
    first string
    last  string
}

struct Person {
    Name
    age int
}

fn main() {
    p := Person{
        first: 'Ada'
        last:  'Lovelace'
        age:   36
    }
    println(p)
}
```
```output
Person{
    Name: Name{
        first: 'Ada'
        last: 'Lovelace'
    }
    age: 36
}
```

Beide Stile sind gültig; die explizite Form `Name: Name{...}` ist klarer, wenn mehrere eingebettete Structs Feldnamen teilen.

## Einbetten für Methoden

Der häufige Grund einzubetten ist die Methoden-Promotion. Ein kleiner wiederverwendbarer Typ bringt sein Verhalten mit:

```v
struct Timestamp {
    created_at i64
}

fn (t Timestamp) age_seconds(now i64) i64 {
    return now - t.created_at
}

struct Note {
    Timestamp
    text string
}

fn main() {
    note := Note{
        Timestamp: Timestamp{
            created_at: 100
        }
        text:       'buy milk'
    }
    println(note.age_seconds(160))
    println(note.text)
}
```
```output
60
buy milk
```

`Note` hat sein eigenes `text` und `age_seconds` von `Timestamp`, ohne irgendetwas zu deklarieren.

## Einen Namenskonflikt auflösen

Wenn zwei eingebettete Typen denselben Namen anbieten, ist die Referenz mehrdeutig und der Compiler lehnt sie ab:

```v ignore
struct Alpha {
    value string = 'from Alpha'
}

struct Beta {
    value string = 'from Beta'
}

struct Outer {
    Alpha
    Beta
}

fn main() {
    o := Outer{}
    println(o.value) // error: ambiguous field `value`
}
```

Die Lösung ist, an der Verwendungsstelle explizit zu sein:

```v
struct Alpha {
    value string = 'from Alpha'
}

struct Beta {
    value string = 'from Beta'
}

struct Outer {
    Alpha
    Beta
}

fn main() {
    o := Outer{}
    println(o.Alpha.value)
    println(o.Beta.value)
}
```
```output
from Alpha
from Beta
```

Ein Feld, das direkt am äußeren Struct deklariert ist, gewinnt gegen ein einzelnes eingebettetes Feld mit demselben Namen:

```v
struct Base {
    value string = 'base'
}

struct Outer {
    Base
    value string = 'outer'
}

fn main() {
    o := Outer{}
    println(o.value)
    println(o.Base.value)
}
```
```output
outer
base
```

## Tiefer gehen

### Eine äußere Methode verdeckt eine hochgezogene

Wenn der äußere Typ eine Methode mit demselben Namen wie eine Methode eines eingebetteten Typs deklariert, gewinnt bei direkten Aufrufen die äußere. Die eingebettete Methode bleibt über den Feldnamen erreichbar:

```v
struct Base {
mut:
    n int
}

fn (mut b Base) bump() {
    b.n++
}

fn (b Base) describe() string {
    return 'Base(${b.n})'
}

struct Child {
    Base
    name string
}

fn (c Child) describe() string {
    return 'Child ${c.name} / ${c.Base.describe()}'
}

fn main() {
    mut c := Child{
        Base: Base{n: 1}
        name: 'x'
    }
    c.bump()
    println(c.n)
    println(c.describe())
    println(c.Base.describe())
}
```
```output
2
Child x / Base(2)
Base(2)
```

`c.bump()` ist die hochgezogene Methode, `c.describe()` ist die von `Child`, und `c.Base.describe()` ist die eingebettete.

### Über Module hinweg werden exportierte Mitglieder hochgezogen

Ein `pub`-Struct aus einem anderen Modul einzubetten zieht seine `pub`-Felder und `pub`-Methoden hoch, sodass der äußere Typ sie wie seine eigenen verwenden kann:

```v ignore
// in module geo
pub struct Name {
pub:
    first string
}

pub fn (n Name) full() string {
    return n.first
}

// in main
import geo

struct Person {
    geo.Name
    age int
}

fn main() {
    p := Person{
        Name: geo.Name{first: 'Ada'}
        age:  36
    }
    println(p.first)    // promoted pub field
    println(p.full())   // promoted pub method
}
```

### Einbetten ist keine Vererbung

Ein eingebettetes Struct ist ein Wert innerhalb eines Structs, keine Basisklasse. Es gibt keinen virtuellen Dispatch: Ein Methodenaufruf auf einem eingebetteten Wert führt die eigene Methode dieses Werts aus. Und eine `Note` kann nicht übergeben werden, wo ein `Timestamp` erwartet wird - übergeben Sie stattdessen `note.Timestamp`:

```v
struct Timestamp {
    created_at i64
}

fn age(t Timestamp, now i64) i64 {
    return now - t.created_at
}

struct Note {
    Timestamp
    text string
}

fn main() {
    note := Note{
        Timestamp: Timestamp{
            created_at: 100
        }
        text:       'buy milk'
    }
    println(age(note.Timestamp, 160))
}
```
```output
60
```

Wenn Sie Polymorphismus brauchen - eine Funktion, die mehrere Typen akzeptiert - verwenden Sie stattdessen ein Interface oder einen Sum Type; siehe [Kapitel 6](ch06-enums-and-sum-types.md).

## Häufige Fehler

| Fehler | Was passiert | Lösung |
|---|---|---|
| `o.value` mit zwei eingebetteten `value`-Feldern | `` ambiguous field `value` `` | Qualifizieren: `o.Alpha.value` |
| Erwarten, dass hochgezogene Felder einen Subtyp bilden | Eine `Note` ist kein `Timestamp` | `note.Timestamp` übergeben |
| Vergessen, das eingebettete Struct zu initialisieren | Es bekommt seinen Nullwert | `Name: Name{...}` oder die hochgezogenen Felder setzen |
| Annehmen, eine äußere Methode werde virtuell überschrieben | Die äußere Methode gewinnt schlicht nach Namen | `c.Base.describe()` für die innere aufrufen |

## Referenz

| Form | Bedeutung |
|---|---|
| `struct Outer { Inner }` | `Inner` als Wert einbetten |
| `Outer{Inner: Inner{...}}` | Den eingebetteten Wert explizit initialisieren |
| `Outer{field: ...}` | Hochgezogene Felder direkt initialisieren |
| `o.field` | Hochgezogener Feldzugriff |
| `o.Inner.field` | Expliziter Feldzugriff |
| `o.method()` | Hochgezogener oder überschriebener Methodenaufruf |
| `o.Inner.method()` | Die Methode des eingebetteten Typs explizit aufrufen |

## Übungen

1. Betten Sie ein `Rect` in ein `Frame` ein und zeigen Sie eine hochgezogene Methode am `Frame`.
2. Schreiben Sie zwei Structs, die beide `Timestamp` einbetten, und rufen Sie `age_seconds` auf beiden auf.
3. Erzeugen Sie absichtlich einen Namenskonflikt und lösen Sie ihn, indem Sie am Aufrufort explizit sind.

## Weiter

[Zugriffsmodifikatoren](ch05-04-access-modifiers.md)
