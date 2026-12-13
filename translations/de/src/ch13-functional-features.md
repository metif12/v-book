# Kapitel 13: Funktionale Merkmale

V ist keine funktionale Sprache, aber es borgt sich die Teile, die Code kürzer machen: Funktionen sind Werte, sie können an andere Funktionen übergeben werden, und sie können Variablen aus dem Gültigkeitsbereich mitführen, in dem sie geschrieben wurden.

## Funktionen sind Werte

Ein Funktionstyp wird wie seine Signatur geschrieben - `fn (int) int` ist „eine Funktion, die ein `int` nimmt und ein `int` zurückgibt":

```v
fn double(x int) int {
    return x * 2
}

fn apply(f fn (int) int, x int) int {
    return f(x)
}

fn main() {
    println(apply(double, 21))
}
```
```output
42
```

## Anonyme Funktionen

Ein Funktionsliteral hat keinen Namen:

```v
fn main() {
    add := fn (a int, b int) int {
        return a + b
    }
    println(add(2, 3))
}
```
```output
5
```

## Closures erfassen Kopien

Eine Closure ist eine Funktion, die Variablen von außen verwendet. V verlangt, dass sie in eckigen Klammern nach `fn` aufgeführt werden:

```v
fn main() {
    mut count := 0
    inc := fn [mut count] () int {
        count++
        return count
    }
    println(inc())
    println(inc())
    println(count)
}
```
```output
1
2
0
```

Die Erfassung ist eine **Kopie**. `inc` besitzt sein eigenes `count` und erhöht es, deshalb gibt es 1 und 2 aus - während `count` in `main` noch 0 ist. Das Erfassen teilt keinen Zustand zurück.

Eine Closure, die zurückgegeben wird, hält ihre erfasste Kopie am Leben:

```v
fn make(start int) fn () int {
    mut n := start
    return fn [mut n] () int {
        n++
        return n
    }
}

fn main() {
    c := make(10)
    println(c())
    println(c())
}
```
```output
11
12
```

## Array-Methoden

Arrays akzeptieren Funktionen, was das meiste abdeckt, das Sie sonst als Schleife schreiben würden:

```v
fn main() {
    nums := [1, 2, 3, 4, 5]
    doubled := nums.map(fn (x int) int {
        return x * 2
    })
    println(doubled)
    evens := nums.filter(fn (x int) bool {
        return x % 2 == 0
    })
    println(evens)
    println(nums.any(fn (x int) bool {
        return x > 4
    }))
    println(nums.all(fn (x int) bool {
        return x > 0
    }))
}
```
```output
[2, 4, 6, 8, 10]
[2, 4]
true
true
```

## Sortieren mit einem Comparator

`sort()` ordnet vergleichbare Elemente; `sort_with_compare` lässt Sie entscheiden. Der Comparator erhält Pointer und gibt negativ, null oder positiv zurück:

```v
fn main() {
    mut nums := [3, 1, 2]
    nums.sort()
    println(nums)
    nums.sort_with_compare(fn (a &int, b &int) int {
        return *b - *a
    })
    println(nums)
}
```
```output
[1, 2, 3]
[3, 2, 1]
```

## Tiefer gehen

- Es gibt kein `reduce` auf Arrays - verwenden Sie eine Schleife oder einen eigenen Helfer.
- Die Erfassungsliste ist Pflicht: eine äußere Variable zu verwenden, ohne sie aufzuführen, ist ein Kompilierfehler.
- Erfassungen sind Kopien, um Zustand zu teilen erfassen Sie also etwas Referenzartiges (ein Array oder eine Map) oder verwenden ein Struct mit Methoden.
- Funktionstypen funktionieren als Parameter, Struct-Felder und Rückgabetypen - so werden Callbacks gebaut.
- Die erfassten Werte einer Closure leben so lange wie die Closure selbst, auch nachdem die Funktion, die sie erzeugt hat, zurückgekehrt ist.

## Häufige Fehler

| Fehler | Was passiert | Lösung |
|---|---|---|
| Eine äußere Variable verwenden, ohne sie aufzuführen | Kompilierfehler: must be explicitly listed as inherited variable | `fn [x] () { ... }` schreiben |
| Erwarten, dass eine Erfassung zurückschreibt | Die äußere Variable bleibt unverändert | Den Wert zurückgeben oder einen geteilten Container erfassen |
| `nums.reduce(...)` aufrufen | Unbekannte Funktion | Eine Schleife verwenden |
| Comparator nimmt `int` statt `&int` | Typkonflikt | `fn (a &int, b &int) int` verwenden |

## Referenz

| Form | Bedeutung |
|---|---|
| `fn (int) int` | Ein Funktionstyp |
| `fn (x int) int { ... }` | Eine anonyme Funktion |
| `fn [x, mut y] () { ... }` | Eine Closure mit Erfassungen |
| `arr.map(fn (x T) U { ... })` | Jedes Element transformieren |
| `arr.filter(fn (x T) bool { ... })` | Passende Elemente behalten |
| `arr.any(...)` / `arr.all(...)` | Trifft eines / treffen alle zu |
| `arr.sort_with_compare(fn (a &T, b &T) int)` | Eigene Reihenfolge |

## Übungen

1. Schreiben Sie `fn apply_all(xs []int, f fn (int) int) []int`, das `f` über das Array mappt.
2. Bauen Sie eine Zähler-Closure und erklären Sie, warum sich die äußere Variable nicht ändert.
3. Sortieren Sie ein Array von Strings nach Länge mit `sort_with_compare`.

## Weiter

[Kapitel 14: Nebenläufigkeit](ch14-concurrency.md)
