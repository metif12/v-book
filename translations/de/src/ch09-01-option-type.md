# Option Type

Ein Option ist ein Wert, der fehlen kann: `?T` ist entweder ein `T` oder `none`. V hat kein `null`, also ist „hier ist nichts" ein Typ, den der Compiler Sie behandeln lässt. Ein Map-Lookup, der danebengreift, oder eine Suche, die nichts findet, geben ein Option zurück.

## Die Grundlagen

Eine Funktion, die `?T` zurückgibt, gibt entweder einen Wert oder `none` zurück:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    println(half(10) or { -1 })
    println(half(7) or { -1 })
    println(half(10))
}
```
```output
5
-1
Option(5)
```

Der `or`-Block läuft nur, wenn das Ergebnis `none` ist, und sein letzter Ausdruck ist der Ersatzwert. Ein Option direkt auszugeben zeigt seinen Wrapper: `Option(5)`.

## Ein Option erzeugen

Jeder Ausdruck lässt sich mit einem Cast in ein Option verwandeln, und mehrere Standardoperationen geben bereits eines zurück - zum Beispiel ein Map-Lookup:

```v
fn main() {
    a := ?int(42)
    b := ?int(none)
    println(a or { 0 })
    println(b or { 8080 })
    m := {
        'v': 1
    }
    println(m['v'] or { 0 })
    println(m['missing'] or { 0 })
}
```
```output
42
8080
1
0
```

Auch ein Struct-Feld kann optional sein, so drückt eine Konfiguration „nicht gesetzt" aus:

```v
struct Config {
mut:
    port ?int
}

fn main() {
    mut c := Config{}
    println(c.port or { 80 })
    c.port = 8080
    println(c.port or { 80 })
    c.port = none
    println(c.port or { 80 })
}
```
```output
80
8080
80
```

## Entpacken

Vier Formen decken den meisten Code ab. Die erste ist ein Standardwert:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    println(half(10) or { 0 })
    println(half(8) or { panic('no half') })
}
```
```output
5
4
```

Die zweite verlässt die Funktion - `or { return }` in `main`, `or { return none }` in einer anderen Option-Funktion:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn quarter(n int) ?int {
    h := half(n) or { return none }
    return h / 2
}

fn main() {
    println(quarter(8) or { -1 })
    println(quarter(7) or { -1 })
}
```
```output
2
-1
```

Die dritte ist der `if`-Guard, der nur in seinem Erfolgszweig entpackt:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    if x := half(10) {
        println('half is ${x}')
    } else {
        println('no half')
    }
    if x := half(7) {
        println('half is ${x}')
    } else {
        println('no half')
    }
}
```
```output
half is 5
no half
```

Die vierte reicht `none` mit `?` an den Aufrufer weiter:

```v
fn inner(n int) ?int {
    if n < 0 {
        return none
    }
    return n * 2
}

fn outer(n int) ?int {
    x := inner(n)?
    return x + 1
}

fn main() {
    println(outer(3) or { -1 })
    println(outer(-1) or { -1 })
}
```
```output
7
-1
```

`?` ist nur in einer Funktion erlaubt, die selbst ein Option zurückgibt.

## Tiefer gehen

**`or` muss den Werttyp erzeugen, oder die Funktion verlassen.** `x or { none }` ist ein Kompilierfehler: Der Block muss ein `int` liefern, nicht `none`. Schreiben Sie `or { return none }`, wenn Sie weiterreichen wollen.

**Ein Option ist kein Boolean.** `if x`, wobei `x` ein `?int` ist, scheitert mit „non-bool type `?int` used as if condition". Verwenden Sie `if x != none`, einen `if`-Guard oder `or`.

**`if x != none` entpackt nur innerhalb des Zweigs.** Draußen ist `x` wieder ein Option:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    x := half(10)
    if x != none {
        println(x + 1)
    }
    println(x)
}
```
```output
6
Option(5)
```

Die erste Zeile gibt `6` aus; die zweite gibt `Option(5)` aus, weil die Prüfung die Variable nicht verändert hat.

**`match` entpackt ebenfalls nicht.** Ein `none`-Zweig funktioniert, aber der `else`-Zweig erhält weiterhin das Option:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    x := half(10)
    match x {
        none { println('none') }
        else { println('some ${x}') }
    }
}
```
```output
some Option(5)
```

Es gibt `some Option(5)` aus. Bevorzugen Sie `or` oder den `if`-Guard, wenn Sie den entpackten Wert wollen.

**Options vergleichen sich nach Wert.** `==` und `!=` funktionieren zwischen zwei Options desselben Typs und gegen `none`:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    a := half(10)
    b := half(10)
    c := half(8)
    println(a == b)
    println(a == c)
    println(a == none)
}
```
```output
true
false
false
```

**`?` und `!` sind nicht austauschbar.** `?` reicht nur ein Option weiter; auf einem Result-Aufruf ist es veraltet („propagating a Result like an Option is deprecated, use `r(n)!`"). `!` auf einem Option-Aufruf ist ein Kompilierfehler.

## Häufige Fehler

| Fehler | Was passiert | Lösung |
|---|---|---|
| `x := f()`, wenn `f` `?T` zurückgibt | Kompilierfehler: Der Aufruf braucht einen `or`-Block oder `?` | `or { ... }` ergänzen oder weiterreichen |
| `if x`, wobei `x` ein `?int` ist | Kompilierfehler: nicht-boolescher Typ | `if x != none` oder ein `if`-Guard |
| `or { none }` | Kompilierfehler: Der Block muss ein `T` liefern | `or { return none }` |
| `f()!` auf einer Option-Funktion | Kompilierfehler: `!` reicht Results weiter | `f()?` oder `or` |
| `r()?` auf einer Result-Funktion | Deprecation-Fehler | `r()!` |
| `x` nach `if x != none` als `int` verwenden | Es ist weiterhin ein Option | Die Verwendung im Zweig halten |
| Annehmen, `match` `else` entpacke | Es hält weiterhin das Option | `or` oder einen Guard verwenden |

## Referenz

| Form | Bedeutung |
|---|---|
| `?T` | Ein `T` oder `none` |
| `none` | Der abwesende Wert |
| `?int(x)` | Ein expliziter Option-Wert |
| `x or { fallback }` | Entpacken oder den Ersatzwert verwenden |
| `x or { return none }` | Entpacken oder weiterreichen |
| `x or { panic('message') }` | Entpacken oder abbrechen |
| `x?` | `none` weiterreichen (Aufrufer gibt `?T` zurück) |
| `if x := f() { } else { }` | Im Erfolgszweig entpacken |
| `if x != none { }` | Prüfen, im Zweig entpackt |
| `m[key]` | Ein Map-Lookup, bereits ein Option |
| `x == y`, `x == none` | Gleichheit von Options |

## Übungen

1. Schreiben Sie `first_even(items []int) ?int`, das die erste gerade Zahl oder `none` zurückgibt. Rufen Sie es mit einem Standardwert und mit `?`-Weiterreichung auf.
2. Geben Sie einem Struct ein optionales Feld. Lesen Sie es mit `or`, weisen Sie `none` zu, lesen Sie es erneut und erklären Sie die beiden Ausgaben.
3. Rufen Sie eine `?int`-Funktion aus einer `!int`-Funktion auf. Lesen Sie den Fehler und beheben Sie ihn dann mit einem `or`-Block, der einen Fehler zurückgibt.

## Weiter

[Result Type](ch09-02-result-type.md)
