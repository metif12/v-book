# Sichtbarkeit

Ein Modul ist eine Grenze, und die Sichtbarkeit entscheidet, was sie überschreitet. V versteckt standardmäßig alles: Eine Deklaration ist nur innerhalb ihres eigenen Moduls verwendbar, bis Sie sie `pub` markieren. Dieser Standard ist Absicht - die Oberfläche eines Moduls bleibt klein, sofern ihr Autor sie nicht öffnet - und der Compiler erzwingt ihn an jeder Verwendungsstelle.

## Die Grundlagen

Beginnen Sie mit einem kleinen Bibliotheksmodul und einem Programm, das es importiert:

```v ignore
// lib/lib.v
module lib

pub const version = '1.0'

pub fn answer() int {
    return helper()
}

fn helper() int {
    return 42
}
```

```v ignore
// main.v
import lib

fn main() {
    println(lib.answer())   // OK: answer is pub
    println(lib.version)    // OK: version is pub
    // println(lib.helper()) // error: function `lib.helper` is private
}
```

`helper` läuft trotzdem - `answer` ruft es innerhalb des Moduls auf - aber Code außerhalb von `lib` kann es nicht benennen.

### Auch Typen haben eine Sichtbarkeit

```v ignore
// lib/lib.v
module lib

pub struct User {
pub:
    name string
}

struct Session {
    token string
}

pub enum Role {
    admin
    guest
}

enum Secret {
    one
}
```

Aus `main` sind `lib.User` und `lib.Role` verwendbar; `lib.Session` und `lib.Secret` nicht:

```v ignore
import lib

fn main() {
    u := lib.User{name: 'Ada'}
    println(u.name)
    println(lib.Role.admin)
    // s := lib.Session{}  // error: struct `lib.Session` was declared as private
    // println(lib.Secret.one) // error: enum `lib.Secret` is private
}
```

### Methoden

Eine Methode ist eine Funktion mit einem Receiver, also nimmt sie `pub` wie jede andere:

```v ignore
module lib

pub struct Counter {
mut:
    n int
}

pub fn (mut c Counter) inc() {
    c.n++
}

fn (c Counter) reset() {
    // private: only lib can call this
}
```

Aus einem anderen Modul ist `inc` aufrufbar und `reset` nicht (`method 'lib.Counter.reset' is private`).

### Felder

Struct-Felder haben ihre eigene Sichtbarkeit, unabhängig von der des Structs. Die Modifikatoren sind Abschnittsheader oder Inline-Präfixe:

```v
struct Account {
mut:
    balance int
pub:
    owner string
pub mut:
    note string
}

fn main() {
    mut a := Account{
        balance: 10
        owner:   'Ada'
        note:    'first'
    }
    a.balance += 5
    a.note = 'second'
    println('${a.owner} ${a.balance} ${a.note}')
}
```
```output
Ada 15 second
```

Innerhalb des besitzenden Moduls ist jedes Feld erreichbar. Aus einem anderen Modul liest sich dasselbe Struct ganz anders:

| Feldmodifikator | Eigenes Modul | Anderes Modul |
|---|---|---|
| (keiner) | lesen + schreiben | kein Zugriff |
| `mut` | lesen + schreiben | kein Zugriff |
| `pub` | lesen + schreiben | lesen |
| `pub mut` | lesen + schreiben | lesen + schreiben |

Zwei Zeilen überraschen die Leute:

- `pub` ist öffentlich, aber außerhalb des Moduls **schreibgeschützt**. Eine Zuweisung scheitert mit `field 'b' of struct 'lib.Mixed' is immutable`.
- `pub mut` ist außerhalb des Moduls öffentlich **und beschreibbar**. Es heißt nicht „nur im Elternmodul veränderlich".

Struct-Literale folgen denselben Regeln. Aus einem anderen Modul dürfen Sie `pub`- und `pub mut`-Felder setzen, aber ein privates Feld zu benennen scheitert mit `cannot access private field 'a' on 'lib.Mixed'`.

## Tiefer gehen

- **Sichtbarkeit ist pro Modul, nicht pro Datei.** Zwei Dateien in `lib/` teilen den Zugriff. Eine private Funktion in `lib.v` ist aus `other.v` im selben Verzeichnis aufrufbar.
- **`v doc` ist die API-Ansicht.** `v doc lib` gibt nur die exportierten Deklarationen aus: öffentliche Konstanten, Funktionen, Typen, Felder und Methoden. Wenn etwas in dieser Ausgabe fehlt, können andere Module es nicht verwenden.
- **Fehler nennen den Modulpfad.** Die Meldungen enthalten den vollen Pfad, etwa `function 'modC.lib.priv_fn' is private`, was präzise, aber wortreich ist.
- **`pub` am Typ ist getrennt von `pub` an seinen Feldern.** Ein öffentliches Struct mit privaten Feldern ist normal: Aufrufer können es halten und weitergeben, aber nur Ihr Modul kann den verborgenen Zustand lesen oder schreiben.
- **Typaliase sind transparent.** In 0.5.3 löst sich ein nicht exportiertes `type Alias = string` noch immer aus einem anderen Modul auf, weil der Alias durch seinen zugrunde liegenden Typ ersetzt wird. Markieren Sie ihn trotzdem `pub`: `v doc` lässt einen privaten Alias weg, er gehört also nicht zur dokumentierten API.
- **Bevorzugen Sie Methoden gegenüber `pub mut`-Feldern.** Ein öffentliches veränderliches Feld erlaubt jedem Importeur, Ihre Invarianten zu brechen. Ein privates Feld plus `pub fn`-Methoden hält die Prüfungen an einem Ort.

## Häufige Fehler

| Fehler | Was passiert | Lösung |
|---|---|---|
| Eine private Funktion aus einem anderen Modul aufrufen | `function 'lib.priv_fn' is private` | Sie `pub` markieren oder einen öffentlichen Wrapper anbieten |
| Eine private Konstante lesen | `constant 'lib.priv_c' is private` | `pub` ergänzen |
| Ein privates Struct verwenden | `struct 'lib.PrivStruct' was declared as private to module 'lib'` | Es als `pub struct` deklarieren |
| Ein privates Feld lesen | `field 'lib.Mixed.a' is not public` | Das Feld `pub` markieren |
| Ein `pub`-Feld schreiben | `field 'b' of struct 'lib.Mixed' is immutable` | `pub mut` oder eine Setter-Methode verwenden |
| Erwarten, dass `mut` ein Feld exportiert | Andere Module können es weiterhin nicht sehen | `pub mut` verwenden |
| Ein privates Feld in einem Literal benennen | `cannot access private field 'a' on 'lib.Mixed'` | Eine Konstruktorfunktion verwenden |
| Eine private Methode aufrufen | `method 'lib.PubStruct.priv_method' is private` | Der Methode `pub` hinzufügen |

## Referenz

| Deklaration | Außerhalb des Moduls sichtbar? |
|---|---|
| `fn f()` | Nein |
| `pub fn f()` | Ja |
| `const c = 1` | Nein |
| `pub const c = 1` | Ja |
| `struct S {}` | Nein |
| `pub struct S {}` | Ja |
| `enum E {}` / `pub enum E {}` | Nein / Ja |
| `type A = int` / `pub type A = int` | Alias löst in beiden Fällen auf; `pub` dokumentiert ihn |
| `fn (s S) m()` | Nein |
| `pub fn (s S) m()` | Ja |

## Übungen

1. Bauen Sie ein Modul `bank` mit einem privaten Feld `balance` und öffentlichen Methoden `balance()` und `deposit()`. Versuchen Sie, den Kontostand aus `main` zu ändern, und lesen Sie den Fehler.
2. Fügen Sie demselben Struct ein `pub`-Feld und ein `pub mut`-Feld hinzu. Finden Sie aus einem anderen Modul heraus, welchem Sie zuweisen können und welchem nicht.
3. Führen Sie `v doc` auf Ihrem Modul aus und vergleichen Sie die Ausgabe mit dem Quellcode. Welche Deklarationen sind verschwunden?

## Weiter

[VPM](ch07-03-vpm.md)
