# Enums

Ein Enum ist ein Typ mit einer festen Menge benannter Werte. Es macht aus einer Menge Konstanten einen Typ, den der Compiler prüfen kann, sodass einer Funktion, die `Color` erwartet, kein Wochentag untergeschoben werden kann. Jede Variante hat intern einen Ganzzahlwert, was Enums billig, hashbar und leicht konvertierbar macht.

## Ein Enum deklarieren

```v
enum Direction {
    up
    down
    left
    right
}

fn turn(d Direction) Direction {
    return match d {
        .up { .right }
        .right { .down }
        .down { .left }
        .left { .up }
    }
}

fn main() {
    mut steps := Direction.up
    println(steps)
    steps = turn(steps)
    println(steps)
    println(int(steps))
}
```
```output
up
right
3
```

Innerhalb eines `match`-Zweigs bedeutet `.up` `Direction.up` - der Typ ist aus dem gematchten Wert bereits bekannt. Die Kurzform funktioniert auch in Zuweisungen, wenn der Zieltyp bekannt ist (`steps = .left`).

## Werte und Konvertierung

Standardmäßig ist die erste Variante `0` und jede folgende um eins höher, daher konvertiert ein Enum nach `int`:

```v
enum HttpStatus {
    ok        = 200
    not_found = 404
    failure   = 500
}

fn main() {
    println(int(HttpStatus.ok))
    println(HttpStatus.not_found)
    println(int(HttpStatus.not_found))
}
```
```output
200
not_found
404
```

Nach einem expliziten Wert zählt die Nummerierung von dort weiter:

```v
enum Code {
    a = -1
    b
    c = 10
    d
}

fn main() {
    println('${int(Code.a)} ${int(Code.b)} ${int(Code.c)} ${int(Code.d)}')
}
```
```output
-1 0 10 11
```

`b` ist `0` (eins nach `-1`) und `d` ist `11` (eins nach `10`).

`E.from(n)` geht den anderen Weg und gibt ein Result zurück, weil nicht jede Ganzzahl eine Variante ist:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := Color.from(1) or {
        println('bad value')
        return
    }
    println(c)
    fallback := Color.from(9) or { Color.red }
    println(fallback)
}
```
```output
green
red
```

`from` scheitert mit `invalid value` bei einer Zahl außerhalb des Bereichs.

## `str()` und eigene Namen

`str()` gibt die Kennung der Variante als String zurück, und `println` verwendet sie:

```v
enum Theme {
    light
    dark
}

fn main() {
    println(Theme.light)
    println(Theme.dark.str())
}
```
```output
light
dark
```

Eine eigene `str()`-Methode zu definieren ersetzt diesen Standard:

```v
enum Color {
    red
    green
    blue
}

fn (c Color) str() string {
    return match c {
        .red { 'RED' }
        .green { 'GREEN' }
        .blue { 'BLUE' }
    }
}

fn main() {
    println(Color.red)
    println('${Color.green}')
}
```
```output
RED
GREEN
```

## Zugrunde liegende Ganzzahltypen

Standardmäßig ist der zugrunde liegende Typ `int`. `as` wählt einen schmaleren, was die Größe des Werts verringert:

```v
enum Small as u8 {
    a
    b
    c
}

fn main() {
    println(sizeof(Small))
    println(int(Small.c))
    println(Small.b)
}
```
```output
1
2
b
```

## Flag-Enums

`@[flag]` macht die Varianten zu Bitflags - Werte `1`, `2`, `4`, ... - sodass sie sich mit `|` kombinieren und mit `&` oder `.has()` prüfen lassen:

```v
@[flag]
enum Permission {
    read
    write
    exec
}

fn main() {
    p := Permission.read | Permission.exec
    println(p)
    println(p.has(.read))
    println(p.has(.write))
    println(int(p))
}
```
```output
Permission{.read | .exec}
true
false
5
```

Flags sind ideal für Optionsmengen, die als eine Ganzzahl reisen.

## Enums als Map-Schlüssel

Enums sind hashbar, daher eignen sie sich gut als Map-Schlüssel - eine Tabelle von Zuständen oder ein Label pro Option:

```v
enum Theme {
    light
    dark
}

fn main() {
    labels := {
        Theme.light: 'Light'
        Theme.dark:  'Dark'
    }
    println(labels[Theme.dark])
    println(labels[Theme.light])
}
```
```output
Dark
Light
```

## Tiefer gehen

### Werte müssen eindeutig sein

Zwei Varianten mit demselben Wert sind ein Kompilierfehler:

```v ignore
enum Dup {
    x = 1
    y = 1 // error: enum value `1` already exists
}
```

Der Compiler schlägt `@[_allow_multiple_values]` vor, wenn Duplikate beabsichtigt sind - zum Beispiel Aliase desselben Zustands - aber verwenden Sie es sparsam, denn `str()` und `from()` können nur eine der Duplikate benennen.

### Nur Gleichheit ist definiert

`==` und `!=` funktionieren auf Enums; Ordnung nicht:

```v ignore
enum Color {
    red
    green
}

fn main() {
    println(Color.red < Color.green) // error: only `==` and `!=` are defined on `enum`
}
```

Konvertieren Sie mit `int()`, wenn Sie vergleichen oder rechnen müssen.

### Eine Ganzzahl zu einem Enum zu casten ist unsicher

`E.from(n)` ist geprüft; ein roher Cast nicht, und V verlangt, dass Sie das sagen:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := unsafe { Color(2) }
    println(c)
}
```
```output
blue
```

### Enum-Matches werden nicht auf Vollständigkeit geprüft

Anders als ein Match auf einem Sum Type muss ein Match auf einem Enum nicht jede Variante abdecken. Wenn der Wert keinen Zweig trifft, ist das Ergebnis undefiniert - oft der Nullwert, manchmal schlimmer. Decken Sie immer jede Variante ab oder fügen Sie `else` hinzu.

## Häufige Fehler

| Fehler | Was passiert | Lösung |
|---|---|---|
| Zwei Varianten mit demselben Wert | `` enum value `1` already exists `` | Jeder einen eindeutigen Wert geben oder mit `@[_allow_multiple_values]` zustimmen |
| `Color.red < Color.green` | `` only `==` and `!=` are defined on `enum` `` | `int(a) < int(b)` vergleichen |
| `Color(2)` ohne `unsafe` | `` casting numbers to enums, should be done inside `unsafe{}` blocks `` | `Color.from(2)` verwenden |
| Ein nicht vollständiger `match` auf einem Enum | Kompiliert; nicht passende Werte erzeugen ein undefiniertes Ergebnis | Jede Variante auflisten oder `else` ergänzen |
| Erwarten, dass `str()` ein eigenes Label zurückgibt | Es gibt die Kennung zurück, sofern Sie es nicht überschreiben | `fn (e E) str() string` definieren |

## Referenz

| Form | Bedeutung |
|---|---|
| `enum E { a b c }` | Varianten mit Werten `0`, `1`, `2` |
| `enum E { a = 10 b }` | Explizite und fortgezählte Werte |
| `enum E as u8` | Schmalerer zugrunde liegender Ganzzahltyp |
| `@[flag] enum E` | Bitflags: `1`, `2`, `4`, ... |
| `E.a` / `.a` | Qualifizierte / Kurzform der Variante |
| `int(e)` | Die zugrunde liegende Ganzzahl |
| `e.str()` | Der Variantenname oder Ihre Überschreibung |
| `E.from(n)` | `!E` aus einer Ganzzahl |
| `unsafe { E(n) }` | Ungeprüfter Cast aus einer Ganzzahl |

## Übungen

1. Modellieren Sie eine Ampel als Enum mit einer `next()`-Methode, die zyklisch rot, grün, gelb durchläuft.
2. Schreiben Sie ein Enum für die Wochentage mit einer Methode `is_weekend() bool`.
3. Geben Sie einem `@[flag]`-Enum für Berechtigungen die Werte `read`, `write`, `exec`; kombinieren Sie zwei und testen Sie jede mit `has()`.

## Weiter

[Sum Types](ch06-02-sum-types.md)
