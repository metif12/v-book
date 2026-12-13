# Result Type

Ein Result ist ein Wert, der einen Fehlschlag tragen kann: `!T` ist entweder ein `T` oder ein Fehler. Anders als bei einer Exception ist der Fehler ein gewöhnlicher Wert, der an den Aufrufer zurückgeht, es wickelt also nichts den Stack ab und nichts wird an Ihrem Code vorbei geworfen. Der Compiler lässt Sie hinsehen.

## Die Grundlagen

Eine Funktion, die `!T` zurückgibt, gibt entweder einen Wert oder einen Fehler zurück:

```v
import strconv

fn parse_number(s string) !int {
    return strconv.atoi(s)
}

fn main() {
    n := parse_number('42') or {
        println('Failed to parse')
        return
    }
    println(n)
}
```
```output
42
```

Der `or`-Block läuft bei einem Fehlschlag. Hier gibt der Fehlerzweig etwas aus und kehrt zurück, sodass der Erfolgspfad `n` direkt verwenden kann.

## Der Fehlerwert

Innerhalb eines `or`-Blocks ist der Fehlschlag als `err` verfügbar, ein `IError` mit einer Meldung und einem numerischen Code:

```v
fn fail() !int {
    return error_with_code('quota exceeded', 429)
}

fn main() {
    fail() or {
        println('${err.code()}: ${err.msg()}')
    }
}
```
```output
429: quota exceeded
```

`error('message')` erzeugt einen Fehler mit Code 0; `error_with_code` setzt beides. Fehler aus der Standardbibliothek tragen oft auch einen Code - ein `os`-Fehler für eine fehlende Datei hat Code 2.

Ein realistischer Fehlerpfad, mit der Meldung, die der Parser erzeugt hat:

```v
import strconv

fn parse_number(s string) !int {
    return strconv.atoi(s)
}

fn main() {
    n := parse_number('4x') or {
        println('Failed to parse: ${err.msg()}')
        -1
    }
    println(n)
}
```
```output
Failed to parse: strconv.atoi: parsing "4x": invalid radix 10 character
-1
```

## Einen Fehlschlag behandeln

Der `or`-Block kann den Ersatzwert erzeugen:

```v
import strconv

fn parse(s string) !int {
    return strconv.atoi(s)
}

fn main() {
    println(parse('7') or { 0 })
    println(parse('x') or { -1 })
    x := parse('8') or { panic(err) }
    println(x)
}
```
```output
7
-1
8
```

Er kann auch die Funktion verlassen: `or { return err }` reicht den Fehlschlag unverändert weiter, und `or { panic(err) }` bricht ab.

Ein `if`-Guard entpackt bei Erfolg, und sein `else`-Zweig hat `err`:

```v
fn check_age(age int) !int {
    if age < 0 {
        return error('age cannot be negative')
    }
    return age
}

fn main() {
    if age := check_age(30) {
        println('ok ${age}')
    } else {
        println('bad: ${err.msg()}')
    }
    if age := check_age(-1) {
        println('ok ${age}')
    } else {
        println('bad: ${err.msg()}')
    }
}
```
```output
ok 30
bad: age cannot be negative
```

## Weiterreichen

Ein `!` nach einem Aufruf gibt den Fehler an Ihren Aufrufer zurück:

```v
fn check_age(age int) !int {
    if age < 0 {
        return error('age cannot be negative')
    }
    return age
}

fn enter(age int) !string {
    a := check_age(age)!
    return 'welcome, ${a}'
}

fn main() {
    println(enter(30) or { 'denied' })
    println(enter(-1) or { 'denied' })
}
```
```output
welcome, 30
denied
```

`or { return err }` tut dasselbe explizit und ist das Idiom, wenn Sie dazwischen Code ausführen müssen:

```v
fn check_age(age int) !int {
    if age < 0 {
        return error('age cannot be negative')
    }
    return age
}

fn enter(age int) !string {
    a := check_age(age) or { return err }
    return 'welcome, ${a}'
}

fn main() {
    println(enter(30) or { 'denied' })
    enter(-1) or { println('top: ${err.msg()}') }
}
```
```output
welcome, 30
top: age cannot be negative
```

## Tiefer gehen

**Ein Result kann keinen Wert tragen.** `!` allein bedeutet „kann scheitern, bei Erfolg nichts" - die Form einer Validierung oder eines Schreibvorgangs:

```v
fn check(ok bool) ! {
    if !ok {
        return error('check failed')
    }
}

fn main() {
    check(true) or { println('unreachable') }
    check(false) or { println('caught ${err.msg()}') }
}
```
```output
caught check failed
```

**Ein Result kann mehrere Werte tragen.** `!(int, int)` ist ein Paar oder ein Fehler, und `or` liefert ein Paar:

```v
fn pair(s string) !(int, int) {
    parts := s.split('-')
    if parts.len != 2 {
        return error('need two parts')
    }
    return parts[0].int(), parts[1].int()
}

fn main() {
    a, b := pair('3-4') or { 0, 0 }
    println('${a} ${b}')
    c, d := pair('bad') or { -1, -1 }
    println('${c} ${d}')
}
```
```output
3 4
-1 -1
```

**`main` kann kein Result zurückgeben.** `fn main() !` ist ein Kompilierfehler: `main` kann keine Werte zurückgeben. Behandeln Sie den Fehlschlag innerhalb von `main`.

**`?` und `!` sind nicht austauschbar.** `?` auf einem Result-Aufruf ist veraltet - der Compiler sagt „propagating a Result like an Option is deprecated, use `r(n)!`". `!` auf einem Option-Aufruf ist ein Kompilierfehler („to propagate a Result, the call must also return a Result type").

**Channels können einen Fehlschlag beim Schließen melden.** `ch.close(error('...'))` speichert einen Fehler im Channel; sobald der Puffer geleert ist, führt das Lesen daraus den `or`-Block mit diesem Fehler in `err` aus:

```v
fn main() {
    ch := chan int{cap: 1}
    ch <- 7
    ch.close(error('producer stopped'))
    println(<-ch or { -1 })
    x := <-ch or {
        println('err: ${err.msg()}')
        -2
    }
    println(x)
}
```
```output
7
err: producer stopped
-2
```

## Häufige Fehler

| Fehler | Was passiert | Lösung |
|---|---|---|
| `x := f()`, wenn `f` `!T` zurückgibt | Kompilierfehler: Der Aufruf braucht einen `or`-Block oder `!` | `or { ... }` oder `!` ergänzen |
| Ein Result als Anweisung verwerfen | Warnung: Es sollte einen `or`-Block oder `!` haben | Es behandeln |
| `r()?` auf einem Result | Deprecation-Fehler | `r()!` |
| `o()!` auf einem Option | Kompilierfehler: Der Aufruf muss ein Result zurückgeben | `o()?` oder `or` |
| `fn main() !` | Kompilierfehler: `main` kann keine Werte zurückgeben | Den Fehler in `main` behandeln |
| `err` außerhalb von `or`/`else` verwenden | Unbekannter Name | Den Code in den Block verschieben |
| Ein `or`-Block ohne Wert für einen `!T`-Aufruf | Kompilierfehler: Der Block muss ein `T` liefern | Einen Wert zurückgeben, oder `return`/`panic` |

## Referenz

| Form | Bedeutung |
|---|---|
| `!T` | Ein `T` oder ein `IError` |
| `!` | Kann scheitern, kein Erfolgswert |
| `error('message')` | Ein Fehler mit Code 0 |
| `error_with_code('message', code)` | Ein Fehler mit einem Code |
| `x or { fallback }` | Entpacken oder den Ersatzwert verwenden |
| `x or { return err }` | Entpacken oder weiterreichen |
| `x or { panic(err) }` | Entpacken oder abbrechen |
| `x!` | Den Fehler weiterreichen (Aufrufer gibt `!T` zurück) |
| `if x := f() { } else { }` | Entpacken; `err` ist im `else` verfügbar |
| `err.msg()`, `err.code()` | Meldung und Code des Fehlers |
| `!(A, B)` | Ein Result mit mehreren Werten |

## Übungen

1. Schreiben Sie `safe_div(a int, b int) !int`, das `error('division by zero')` zurückgibt, wenn `b == 0`. Behandeln Sie es einmal mit einem Standardwert und einmal mit `return err`.
2. Schreiben Sie eine `!(int, int)`-Funktion und destrukturieren Sie sie in einem `or`-Block.
3. Öffnen Sie einen Channel, schließen Sie ihn mit `error('stopped')` und geben Sie die Meldung aus dem `or`-Block eines Empfangs aus.

## Weiter

[Eigene Fehler](ch09-03-custom-errors.md)
