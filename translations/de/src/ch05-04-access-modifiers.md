# Zugriffsmodifikatoren

V versteckt standardmäßig alles. Sie öffnen genau das, was Sie teilen wollen, auf zwei Ebenen: ganze Deklarationen und einzelne Struct-Felder.

## Deklarationen sind privat zu ihrem Modul

Eine Funktion, ein Struct, ein Enum, eine Konstante oder ein Typ ist nur innerhalb seines eigenen Moduls sichtbar, sofern es nicht `pub` markiert ist:

```v ignore
module math

fn helper() int {          // private: math only
    return 42
}

pub fn answer() int {      // public: importers can call it
    return helper()
}
```

Eine öffentliche Funktion darf einen privaten Typ zurückgeben: Der Aufrufer kann den Wert und seine öffentlichen Felder verwenden, ohne den Typ zu benennen. Siehe [Modulsystem](ch07-01-module-system.md) für die Anordnung von Modulen.

## Struct-Felder: fünf Optionen

Struct-Felder sind standardmäßig privat und unveränderlich. `pub` und `mut` ändern das, als Abschnittsheader oder inline vor einem einzelnen Feld:

```v
struct Foo {
    a int // private immutable (default)
mut:
    b int // private mutable
    c int // several fields can share one section
pub:
    d int // public immutable (readonly)
pub mut:
    e int // public and mutable
}
```

Inline-Modifikatoren erhalten die Deklarationsreihenfolge:

```v
struct Record {
    a         int
    mut b     int
    pub c     int
    pub mut d int
}
```

Ein Inline-Modifikator gilt nur für dieses Feld (oder die kommagetrennte Gruppe); die folgenden Felder kehren zu den Regeln des Abschnitts zurück.

## Was jede Kombination erlaubt

| Feldmodifikator | Eigenes Modul | Anderes Modul |
|---|---|---|
| (keiner) | lesen | kein Zugriff |
| `mut` | lesen + schreiben | kein Zugriff |
| `pub` | lesen | lesen |
| `pub mut` | lesen + schreiben | lesen + schreiben |
| `__global` | lesen + schreiben | lesen + schreiben |

Ein Feld ist nur beschreibbar, wenn es `mut` oder `pub mut` (oder `__global`) ist: Die *Variable* als `mut` zu deklarieren reicht nicht. `pub` allein ist überall schreibgeschützt, selbst innerhalb seines eigenen Moduls.

`__global` ist absichtlich hässlich - es ist eine global-artige Notausstiegsluke und nicht empfohlen.

## Ein ausgearbeitetes Beispiel

Alles unten ist ein Modul, daher ist jedes Feld erreichbar:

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
    u.email = 'b@example.com' // writable here: same module
    println('${u.name} ${u.age} ${u.email}')
}
```
```output
Alice 30 b@example.com
```

Aus einem anderen Modul liest sich dasselbe Struct anders:

```v ignore
import app

fn main() {
    mut u := app.User{name: 'Alice', age: 30, email: 'a@example.com'}
    println(u.age)   // OK: pub
    println(u.email) // OK: pub mut is readable outside
    u.email = 'x'    // OK: pub mut is also writable outside
    // println(u.name) // error: private field
}
```

## Auch Methoden haben eine Sichtbarkeit

Eine Methode ist `pub` wie jede Funktion:

```v
struct Account {
mut:
    balance int
}

pub fn (a Account) balance() int {
    return a.balance
}

fn (mut a Account) deposit(n int) {
    a.balance += n
}

fn main() {
    mut a := Account{}
    a.deposit(10)
    println(a.balance())
}
```
```output
10
```

## Tiefer gehen

- Sichtbarkeit wird pro Modul geprüft, nicht pro Datei: Zwei Dateien im selben Modul teilen den Zugriff.
- `pub` am Struct ist getrennt von `pub` an seinen Feldern - ein öffentliches Struct kann weiterhin private Felder haben.
- Private Felder sind von innerhalb des Moduls mit einem Struct-Literal initialisierbar; außerhalb kann das Literal sie nicht benennen.
- Neueres V erlaubt außerdem Inline-Feldmodifikatoren (`pub mut d int`), die vfmt erhält.

## Häufige Fehler

| Fehler | Warum | Lösung |
|---|---|---|
| `u.name` aus einem anderen Modul | Private Felder sind nur im Modul | Eine öffentliche Methode ergänzen |
| Struct ist `pub`, Felder nicht | Felder haben ihre eigene Sichtbarkeit | Die Felder ebenfalls markieren |
| Erwarten, dass `mut` ein Feld exportiert | `mut` ist modulprivat | `pub mut` verwenden |
| Ein `pub`-Feld schreiben | `pub` ist überall schreibgeschützt | `pub mut` verwenden |

## Übungen

1. Definieren Sie ein `BankAccount`, dessen Kontostand privat ist, mit den `pub`-Methoden `balance()` und `deposit()`.
2. Erklären Sie, was `pub` an einem Struct offenlegt und was nicht.
3. Warum ist `__global` so geschrieben?

## Weiter

[Kapitel 6: Enums und Sum Types](ch06-enums-and-sum-types.md)
