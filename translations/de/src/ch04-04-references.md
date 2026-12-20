# Referenzen

Eine Referenz - geschrieben `&T` - ist ein Wert, der auf einen anderen Wert zeigt. Sie hat zwei alltägliche Verwendungen: das Kopieren großer Daten vermeiden und einer Funktion erlauben, den Wert ihres Aufrufers zu ändern.

## Adressen und Dereferenzierung

`&x` ist die Adresse von `x`; `*p` liest den Wert an Adresse `p`:

```v
struct Point {
    x int
    y int
}

fn main() {
    x := 42
    p := &x
    println(*p)      // * reads through the pointer
    pt := Point{x: 1, y: 2}
    q := &pt
    println(q.x)     // fields are dereferenced automatically
    println((*q).y)  // the explicit form
}
```
```output
42
1
2
```

`p` ist ein `&int` und `q` ist ein `&Point`. Der Typ sagt, was auf der anderen Seite liegt.

## Referenzen als Parameter

Ein Pointer-Parameter vermeidet das Kopieren eines großen Structs. Um den Wert dahinter zu ändern, müssen sowohl der Parameter als auch das Argument als `mut` markiert sein:

```v
struct Counter {
mut:
    n int
}

fn bump(mut c &Counter) {
    c.n++
}

fn main() {
    mut c := Counter{}
    bump(mut &c)
    println(c.n)
}
```
```output
1
```

Die übliche Form ist dieselbe Idee, ohne `&` am Aufrufort zu schreiben: Ein `mut`-Struct-Parameter wird ohnehin per Referenz übergeben:

```v
struct Counter {
mut:
    n int
}

fn bump(mut c Counter) {
    c.n++
}

fn main() {
    mut c := Counter{}
    bump(mut c)
    println(c.n)
}
```
```output
1
```

`mut` ist nur für Arrays, Interfaces, Maps, Pointer, Structs und deren Aliase erlaubt. Eine Zahl kann nicht veränderlich übergeben werden - geben Sie den neuen Wert zurück:

```v
fn inc(x int) int {
    return x + 1
}

fn main() {
    n := 41
    println(inc(n))
}
```
```output
42
```

## Arrays sind bereits referenzartig

Eine Array-Variable hält einen Header, der auf ihren Puffer zeigt, daher ändert eine Funktion mit einem `mut`-Array-Parameter die Elemente des Aufrufers:

```v
fn modify(mut arr []int) {
    arr << 42
}

fn main() {
    mut data := [1, 2, 3]
    modify(mut data)
    println(data)
}
```
```output
[1, 2, 3, 42]
```

## Methoden mit Pointer-Receivern

Methoden sind Funktionen mit einem Receiver; `mut` am Receiver funktioniert genauso (siehe [Structs](ch05-structs.md)):

```v
struct Counter {
mut:
    n int
}

fn (mut c Counter) inc() {
    c.n++
}

fn main() {
    mut c := Counter{}
    c.inc()
    println(c.n)
}
```
```output
1
```

## Lebensdauern: Eine Referenz darf ihren Wert nicht überleben

Eine Referenz ist nur gültig, solange der Wert, auf den sie zeigt, lebt. Die Adresse einer lokalen Variable zurückzugeben ist ein Bug - der Frame ist weg, wenn der Aufrufer sie liest:

```v ignore
fn bad() &int {
    x := 42
    return &x // the frame dies: this address is stale
}
```

V hat keine Lifetime-Annotationen im Rust-Stil; es prüft, was es zur Kompilierzeit prüfen kann, und der Rest ist Ihre Verantwortung.

## Tiefer gehen

- Die Adresse eines Lokals ist eine Stack-Adresse. `&x` ist in sicherem Code erlaubt, aber sie über die Lebensdauer der Variable hinaus zu speichern ist nicht sicher.
- Pointer-Arithmetik (`p + 1`) ist nur innerhalb von `unsafe` verfügbar - siehe [Kapitel 12: Fortgeschrittene Merkmale](ch12-advanced-features.md).
- C-Interop reicht rohe Pointer (`voidptr`) über die Grenze; die Regeln, sie am Leben zu halten, stehen in [C-Interop](ch15-c-interop.md).

## Häufige Fehler

| Fehler | Was passiert | Lösung |
|---|---|---|
| `fn f(mut x int)` | Kompilierfehler: veränderliche Argumente sind nur für Arrays, Interfaces, Maps, Pointer, Structs oder deren Aliase erlaubt | Den neuen Wert zurückgeben |
| `bump(c)` für `fn bump(mut c Counter)` | Kompilierfehler: Das Argument ist nicht veränderlich | `bump(mut c)` aufrufen |
| Durch einen veralteten Pointer lesen | Undefiniertes Verhalten | Den Besitzer am Leben halten |
| Erwarten, dass `&` kopiert | Es zeigt; es klont nicht | `.clone()` für eine Kopie verwenden |

## Referenz

| Form | Bedeutung |
|---|---|
| `&x` | Adresse von `x` |
| `p := &T{}` | Pointer auf einen neuen Struct-Wert |
| `*p` | Der Wert, auf den `p` zeigt |
| `p.field` | Feldzugriff durch einen Pointer (Auto-Dereferenzierung) |
| `fn f(x &T)` | Durch einen Pointer lesen |
| `fn f(mut x &T)` + `f(mut &x)` | Durch einen Pointer ändern |
| `fn f(mut x T)` + `f(mut x)` | Der übliche Weg, ein Struct-Argument zu ändern |

## Übungen

1. Schreiben Sie `fn swap(mut a int, mut b int)` - erklären Sie dann, warum es nicht kompiliert, und schreiben Sie stattdessen `swap(a int, b int) (int, int)`.
2. Erstellen Sie ein `Counter`-Struct mit den Methoden `inc()` und `reset()` und rufen Sie beide auf.
3. Sagen Sie voraus, was `println(*q)` für ein `&Point` ausgibt - und prüfen Sie es dann.

## Weiter

[Memory Internals](ch04-05-memory-internals.md)
