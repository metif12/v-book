# Kapitel 9: Fehlerbehandlung

In den meisten Sprachen ist ein Fehlschlag eine Exception: Sie wickelt den Stack ab und kann überall landen. In V ist ein Fehlschlag ein Wert, und der Aufrufer muss sich darum kümmern. Es gibt zwei Formen:

- **Option** `?T` - entweder ein `T` oder `none`. Verwenden Sie sie, wenn die einzig nützliche Antwort „es gibt nichts" ist.
- **Result** `!T` - entweder ein `T` oder ein Fehler. Verwenden Sie ihn, wenn etwas schiefging und der Aufrufer wissen möchte, warum.

Der Compiler verfolgt beide, Sie können den Wert eines fehlschlagenden Aufrufs also nicht verwenden, ohne ihn zu behandeln oder weiterzureichen. Dieses Kapitel behandelt die beiden Typen, den `or`-Block, der sie behandelt, und wie Sie eigene Fehlertypen definieren. Seine drei Abschnitte gehen auf jeden Teil im Detail ein.

## Die Grundlagen

Eine Option-Funktion gibt einen Wert oder `none` zurück:

```v
struct User {
    id   int
    name string
}

fn find_user(id int) ?User {
    if id == 0 {
        return none
    }
    return User{id: id, name: 'Alice'}
}

fn main() {
    user := find_user(0) or {
        println('User not found')
        return
    }
    println(user.name)
}
```
```output
User not found
```

Eine Result-Funktion gibt einen Wert oder einen Fehler zurück:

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

## Zwei Formen, eine Idee

| | Option `?T` | Result `!T` |
|---|---|---|
| Erfolgswert | das `T` | das `T` |
| Fehlerwert | `none` | ein `IError` |
| Weiterreichen mit | `?` | `!` |
| Behandeln mit | `or { }`, `if`-Guard | `or { }`, `if`-Guard |

Die Behandlungs-Syntax ist für beide gleich. Was sich unterscheidet, ist der Fehlerwert: `none` trägt keine Information, ein Fehler trägt eine Meldung und einen Code.

## Einen Fehlschlag behandeln

`or { }` ist das Arbeitspferd. Der Block läuft nur bei einem Fehlschlag, und sein letzter Ausdruck ist der Ersatzwert:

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

Der Block kann auch die Funktion verlassen, statt einen Wert zu erzeugen:

- `or { return }` - aufgeben, in einer Funktion ohne Rückgabewert.
- `or { return none }` - den Fehlschlag in `none` verwandeln, in einer `?T`-Funktion.
- `or { return err }` - den Fehlschlag unverändert weiterreichen, in einer `!T`-Funktion.
- `or { panic(err) }` - abbrechen, wenn der Fehlschlag nicht behebbar ist.

Ein `if`-Guard entpackt bei Erfolg und gibt dem Fehlschlag seinen eigenen Zweig:

```v
import strconv

fn main() {
    if n := strconv.atoi('42') {
        println('ok ${n}')
    } else {
        println('bad: ${err.msg()}')
    }
    if n := strconv.atoi('4x') {
        println('ok ${n}')
    } else {
        println('bad: ${err.msg()}')
    }
}
```
```output
ok 42
bad: strconv.atoi: parsing "4x": invalid radix 10 character
```

## Weiterreichen

Innerhalb einer Option-Funktion gibt ein `?` nach einem Aufruf `none` nach oben zurück. Innerhalb einer Result-Funktion gibt ein `!` den Fehler nach oben zurück:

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

```v
import strconv

fn double(s string) !int {
    n := strconv.atoi(s)!
    return n * 2
}

fn main() {
    println(double('21') or { -1 })
    println(double('x') or { -1 })
}
```
```output
42
-1
```

`?` reicht nur ein Optional weiter und `!` nur ein Result. Der Compiler prüft, dass der Aufrufer den passenden Typ zurückgibt.

## Tiefer gehen

- **`err` hat einen Gültigkeitsbereich.** Es existiert nur innerhalb eines `or`-Blocks oder des `else`-Zweigs eines `if`-Guards. Es ist ein `IError` mit `msg()` und `code()`.
- **`main` kann nicht scheitern.** `fn main() !` ist ein Kompilierfehler („function `main` cannot return values"), behandeln Sie das Result also in `main`.
- **Options sind keine Booleans.** `if x`, wobei `x` ein `?int` ist, ist ein Kompilierfehler; verwenden Sie `if x != none`, einen `if`-Guard oder `or`.
- **`match` entpackt nicht.** In `match opt { none { } else { } }` hält der `else`-Zweig weiterhin das Optional, nicht den Wert.
- **Channels können einen Fehlschlag tragen.** `ch.close(error('producer stopped'))` bewirkt, dass `<-ch or { }` diesen Fehler als `err` offenlegt, sobald der Puffer geleert ist.

Ein Fehlschlag, den Sie nicht behandeln können, ist ein Programmierfehler, und `panic` ist das richtige Werkzeug dafür: ein unmöglicher Zustand, eine gebrochene Invariante. Geben Sie einen Fehler für alles zurück, von dem ein Aufrufer vernünftigerweise sich erholen könnte: eine fehlende Datei, schlechte Eingabe, eine gescheiterte Anfrage. Die Standardbibliothek-I/O gibt Fehler zurück; reservieren Sie `panic` für Zustände, die nie passieren sollten.

## Häufige Fehler

| Fehler | Was passiert | Lösung |
|---|---|---|
| `x := f()`, wenn `f` `!T` oder `?T` zurückgibt | Kompilierfehler: Der Aufruf braucht einen `or`-Block oder `!`/`?` | `or { ... }` ergänzen oder weiterreichen |
| Ein Result als Anweisung verwerfen | Warnung: Es sollte einen `or`-Block oder `!` haben | Es behandeln |
| `if x`, wobei `x` ein `?int` ist | Kompilierfehler: nicht-boolescher Typ `?int` als if-Bedingung | `if x != none` oder ein `if`-Guard |
| `or { none }` | Kompilierfehler: Der `or`-Block muss einen Wert vom Typ `T` liefern | `or { return none }` |
| `r()?` auf einem Result | Deprecation-Fehler: ein Result wie ein Option weiterreichen | `r()!` verwenden |
| `o()!` auf einem Option | Kompilierfehler: Um ein Result weiterzureichen, muss der Aufruf ein Result zurückgeben | `o()?` oder `or` verwenden |
| `fn main() !` | Kompilierfehler: `main` kann keine Werte zurückgeben | Den Fehler in `main` behandeln |
| `err` außerhalb von `or`/`else` verwenden | Unbekannter Name | Den Code in den Block verschieben |

## Referenz

| Form | Bedeutung |
|---|---|
| `?T` | Option: ein `T` oder `none` |
| `!T` | Result: ein `T` oder ein `IError` |
| `!` | Result ohne Erfolgswert |
| `none` | Die Abwesenheit eines Werts |
| `error('message')` | Ein Fehlerwert mit einer Meldung |
| `error_with_code('message', code)` | Ein Fehlerwert mit Meldung und Code |
| `x or { fallback }` | Entpacken oder den Block ausführen |
| `x?` | `none` weiterreichen (Aufrufer gibt `?T` zurück) |
| `x!` | Den Fehler weiterreichen (Aufrufer gibt `!T` zurück) |
| `if x := f() { } else { }` | Im Erfolgszweig entpacken |
| `if x != none { }` | Ein Optional prüfen, im Zweig entpackt |
| `err` | Der Fehlschlag in `or`/`else` |
| `err.msg()`, `err.code()` | Meldung und Code des Fehlers |

## Übungen

1. Schreiben Sie `half(n int) ?int`, das für ein ungerades `n` `none` zurückgibt. Rufen Sie es einmal mit `or { 0 }` und einmal mit `or { return }` auf.
2. Schreiben Sie `read_text(path string) !string` um `os.read_file`. Rufen Sie es mit `or { panic(err) }` und mit einem Ersatz-String auf.
3. Rufen Sie eine `!int`-Funktion aus einer `?int`-Funktion auf. Lesen Sie den Compilerfehler und beheben Sie ihn dann mit `or { return none }`.

Der Rest dieses Kapitels behandelt jeden Teil der Reihe nach: [Option Type](ch09-01-option-type.md), [Result Type](ch09-02-result-type.md) und [Eigene Fehler](ch09-03-custom-errors.md).
