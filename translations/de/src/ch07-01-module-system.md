# Modulsystem

Ein V-Programm ist eine Menge von Modulen. Ein Modul ist ein Verzeichnis von `.v`-Dateien, die einen Namensraum teilen: Jede Deklaration in diesem Verzeichnis sieht jede andere, unabhängig davon, in welcher Datei sie liegt. Importe verbinden Module, und der Modulname ist das, was Sie vor dem Punkt schreiben.

Dieses Design ist der Grund, warum ein V-Projekt lesbar bleibt, während es wächst. Sie teilen Code nach Verantwortlichkeit in Ordner, jeder Ordner bekommt einen Namensraum, und eine Datei kann einen anderen Ordner nur über einen expliziten `import` erreichen.

## Die Grundlagen

### Ein Programm ist ein Modul

Jede `.v`-Datei gehört zu einem Modul. Der Einstiegspunkt ist `fn main()` im Modul `main`, und eine Datei ohne Moduldeklaration ist Teil von `main`:

```v
fn main() {
    println('hello from module main')
}
```
```output
hello from module main
```

Die Deklaration auszuschreiben ist ebenfalls erlaubt und nützlich, wenn eine Datei nicht offensichtlich der Einstiegspunkt ist:

```v
module main

fn main() {
    println('explicit module main')
}
```
```output
explicit module main
```

### Ein Modul importieren

`import` bringt ein anderes Modul in die Datei. Danach rufen Sie seine öffentlichen Deklarationen über den Modulnamen auf:

```v
import math

fn main() {
    println(math.sqrt(16))
    println(math.max(2, 7))
}
```
```output
4.0
7
```

Ein Import gilt pro Datei, nicht pro Projekt. Eine andere Datei im selben Modul muss ihren eigenen `import` schreiben, wenn sie `math` ebenfalls verwenden will.

### Ihr eigenes Modul

Ein Modul ist einfach ein Verzeichnis neben Ihrem Code:

```
my_project/
├── v.mod
├── main.v
└── calc/
    ├── calc.v
    └── extra.v
```

`calc/calc.v` deklariert das Modul und markiert mit `pub`, was die Außenwelt verwenden darf:

```v ignore
module calc

pub const version = '1.0'

pub fn add(a int, b int) int {
    return a + b
}

fn secret() int {
    return 42
}
```

`calc/extra.v` ist eine zweite Datei im selben Modul. Sie teilt den Namensraum und ruft `add` und `secret` ohne Import auf:

```v ignore
module calc

pub fn double(x int) int {
    return add(x, x)
}

pub fn answer() int {
    return secret()
}
```

`main.v` importiert das Verzeichnis über seinen Modulnamen:

```v ignore
import calc

fn main() {
    println(calc.add(2, 3))
    println(calc.double(4))
    println(calc.answer())
    println(calc.version)
}
```

### Ein Projekt ausführen

Es gibt zwei verschiedene Befehle, und der Unterschied zählt:

```bash
v run .          # compile every .v file in the main module directory
v run main.v     # compile just this file
```

`v run .` ist der Projektbefehl. Wenn `main.v` einen Helfer aufruft, der in `util.v` liegt, sieht nur `v run .` ihn; `v run main.v` meldet `unknown function: helper`. Verwenden Sie `v run .`, während Sie ein Mehrdatei-Programm entwickeln.

### Selektive Importe und Aliase

Ein vollständiger Import ist nicht die einzige Form. Geschweifte Klammern bringen bestimmte Namen in den Gültigkeitsbereich, und `as` benennt das Modul um:

```v
import math as m

fn main() {
    println(m.abs(-3))
}
```
```output
3
```

```v
import math { max, min }

fn main() {
    println(max(2, 7))
    println(min(2, 7))
}
```
```output
7
2
```

Ein selektiver Import ist weiterhin ein Modulimport - der Compiler prüft, dass jeder aufgeführte Name existiert und öffentlich ist.

### Submodule

Ein Verzeichnis innerhalb eines Modulverzeichnisses ist ein Submodul. Sein Modulname ist sein eigener Verzeichnisname, und der Importpfad verbindet beides mit einem Punkt:

```
shapes/
├── shapes.v          module shapes
└── circle/
    └── circle.v      module circle
```

```v ignore
// shapes/circle/circle.v
module circle

import math

pub fn area(r f64) f64 {
    return math.pi * r * r
}

pub fn name() string {
    return 'circle'
}
```

```v ignore
// main.v
import shapes.circle

fn main() {
    println(circle.area(2))
    println(circle.name())
}
```

Der Importpfad ist `shapes.circle`, aber der Name, den Sie aufrufen, ist das letzte Segment: `circle.area`, nicht `shapes.circle.area`.

### v.mod

`v.mod` markiert die Wurzel eines Projekts und beschreibt es:

```v ignore
Module {
    name: 'my_project'
    description: 'My first V project'
    version: '0.1.0'
    license: 'MIT'
    dependencies: []
}
```

Ein einfacher Build braucht sie nicht - `v run .` kompiliert einen Ordner auch ohne sie - aber VPM, `v link` und die Abhängigkeitsauflösung lesen sie, daher sollte jedes Projekt, das geteilt oder installiert wird, eine haben. Die Liste `dependencies` ist das, was `v install` ohne Argumente installiert.

### Modulinitialisierung

Ein Modul darf `fn init()` deklarieren. Es läuft einmal, wenn das Modul importiert wird, vor `main`:

```v ignore
// db/db.v
module db

fn init() {
    println('db ready')
}

pub fn connect() string {
    return 'connected'
}
```

Halten Sie `init` klein. Es läuft als Seiteneffekt eines Imports, was es zu einem schlechten Ort für Arbeit macht, die der Aufrufer nicht erwartet.

## Tiefer gehen

- **Ein Namensraum pro Modul.** Alle Dateien in einem Verzeichnis teilen ihn. Die Dateireihenfolge spielt keine Rolle, und ein privater Helfer in `calc.v` ist aus `extra.v` aufrufbar.
- **Der Modulname muss zum Verzeichnisnamen passen.** Ein Verzeichnis `calc`, dessen Datei `module maths` sagt, scheitert mit `bad module definition: main.v imports module "calc" but calc/calc.v is defined as module 'maths'`.
- **Der Suchpfad** ist der Projektordner, `vlib` (die Standardbibliothek) und die globalen Modulordner (VMODULES). Deshalb findet `import math` die Standardbibliothek, während `import calc` Ihren Ordner findet.
- **Kompilierzeit-Ortskonstanten.** `@MOD` ist der aktuelle Modulname und `@FILE` der aktuelle Dateipfad:

  ```v
  fn main() {
      println(@MOD)
  }
  ```
```output
main
```

  In einem Bibliotheksmodul gibt `@MOD` den Namen dieses Moduls aus; in einem Programm gibt es `main` aus.
- **Dokumentation folgt der Sichtbarkeit.** `v doc calc` gibt die öffentliche API des Moduls aus - Konstanten, Funktionen, Typen und Methoden, die `pub` sind - was es zu einem schnellen Weg macht, zu prüfen, was ein Modul tatsächlich offenlegt.
- **Wiederverwenden Sie keinen Namen aus der Standardbibliothek.** Ein lokales Modul namens `math` kollidiert auf C-Ebene mit `vlib/math` (`conflicting types for 'math__abs'`). Wählen Sie einen projektspezifischen Namen.

## Häufige Fehler

| Fehler | Was passiert | Lösung |
|---|---|---|
| `module maths` in einem Verzeichnis namens `calc` | `bad module definition: main.v imports module "calc" but calc/calc.v is defined as module 'maths'` | Den Modulnamen gleich dem Verzeichnisnamen machen |
| `v run main.v`, während ein Helfer in `util.v` liegt | `unknown function: helper` | `v run .` verwenden |
| Ein Modul importieren und nie verwenden | Warnung: `module 'os' is imported but never used` | Den Import entfernen oder `import os as _` schreiben |
| Ein Modul nach einem aus der Standardbibliothek benennen | Ein Typkonflikt auf C-Ebene beim Bauen | Einen eindeutigen Modulnamen wählen |
| `shapes.circle.area()` für `import shapes.circle` aufrufen | `unknown function` auf `shapes` | `circle.area()` aufrufen |
| `pub` an der importierten Funktion vergessen | `function ... is private` | Die Deklaration `pub` markieren |

## Referenz

| Form | Bedeutung |
|---|---|
| `module name` | Deklariert das Modul dieser Datei (für `main` optional) |
| `import m` | Modul `m` importieren, als `m.fn()` aufrufen |
| `import m { a, b }` | Modul `m` importieren, `a` und `b` in den Gültigkeitsbereich bringen |
| `import m as x` | Modul `m` importieren, als `x.fn()` aufrufen |
| `import parent.child` | Ein Submodul importieren, als `child.fn()` aufrufen |
| `pub fn f()` | Eine Funktion für andere Module exportieren |
| `pub const c = 1` | Eine Konstante exportieren |
| `pub struct S {}` | Einen Typ exportieren |
| `fn init()` | Einmal ausführen, wenn das Modul importiert wird |
| `@MOD` / `@FILE` | Aktueller Modulname / Dateipfad |
| `v run .` | Das Hauptmodul im aktuellen Verzeichnis bauen und ausführen |
| `v run file.v` | Eine Datei bauen und ausführen |
| `v doc m` | Die öffentliche API des Moduls `m` ausgeben |

## Übungen

1. Erstellen Sie ein Modul `greet` mit `pub fn hello(name string) string`, importieren Sie es aus `main.v` und führen Sie das Projekt mit `v run .` aus.
2. Teilen Sie ein Programm in zwei Dateien im selben Modul auf: einen privaten Helfer in `util.v`, den `main.v` verwendet. Bestätigen Sie, dass `v run main.v` scheitert und `v run .` gelingt.
3. Fügen Sie ein Submodul `shapes/circle` hinzu und importieren Sie es als `shapes.circle`. Erklären Sie, warum der Aufruf `circle.area(2)` und nicht `shapes.circle.area(2)` lautet.

## Weiter

[Sichtbarkeit](ch07-02-visibility.md)
