# Eigene Fehler

Vs Fehlertyp ist das Interface `IError`: Alles mit `msg() string` und `code() int` ist ein Fehler. Eine Bibliothek kann einen strukturierten Fehler zurückgeben, der Daten statt eines Satzes trägt, und der Aufrufer kann entscheiden, was ein bestimmter Fehlschlag bedeutet, ohne auf die Meldung zu matchen.

## Die Grundlagen

Jeder Typ, der beide Methoden implementiert, ist ein Fehler:

```v
struct ValidationError {
    field   string
    message string
}

fn (e ValidationError) msg() string {
    return 'invalid ${e.field}: ${e.message}'
}

fn (e ValidationError) code() int {
    return 100
}

fn validate_age(age int) ! {
    if age < 0 {
        return ValidationError{
            field:   'age'
            message: 'must not be negative'
        }
    }
}

fn main() {
    validate_age(-1) or {
        println('${err.code()}: ${err.msg()}')
    }
}
```
```output
100: invalid age: must not be negative
```

Eine Funktion, die scheitern kann, gibt ein Result zurück: `!` für ein Result ohne Erfolgswert oder `!T` für ein Result, das einen trägt.

## Die Daten des Fehlers lesen

Ein eigener Fehler ist ein normaler Struct-Wert, der aus einer `!`-Funktion zurückkommt. Weil er ein Struct ist, kann der Aufrufer seine Felder nach einer Typprüfung lesen:

```v
struct RangeError {
    value int
    max   int
}

fn (e RangeError) msg() string {
    return '${e.value} is above ${e.max}'
}

fn (e RangeError) code() int {
    return 422
}

fn check(n int) !int {
    if n > 10 {
        return RangeError{
            value: n
            max:   10
        }
    }
    return n
}

fn main() {
    check(12) or {
        if err is RangeError {
            println('bad value: ${err.value}, max ${err.max}')
        }
    }
}
```
```output
bad value: 12, max 10
```

`err is RangeError` prüft den dynamischen Typ und engt `err` innerhalb des Zweigs darauf ein.

## Auf einen Fehlertyp matchen

`match` ist die Mehrweg-Version von `is`:

```v
struct NotFoundError {
    key string
}

fn (e NotFoundError) msg() string {
    return 'missing ${e.key}'
}

fn (e NotFoundError) code() int {
    return 300
}

struct LockedError {
    until i64
}

fn (e LockedError) msg() string {
    return 'locked until ${e.until}'
}

fn (e LockedError) code() int {
    return 301
}

fn lookup(k string) !string {
    if k == 'locked' {
        return LockedError{until: 5}
    }
    return NotFoundError{
        key: k
    }
}

fn main() {
    lookup('cache') or {
        match err {
            NotFoundError {
                println('missing ${err.key}')
            }
            LockedError {
                println('locked until ${err.until}')
            }
            else {
                println(err.msg())
            }
        }
    }
}
```
```output
missing cache
```

Anders als ein `match` auf einem Sum Type kennt der Compiler nicht jeden Fehlertyp, den eine Funktion zurückgeben kann - `err` ist ein Interface `IError`. Ein `match` ohne `else` tut bei einem nicht passenden Fehler stillschweigend nichts, schreiben Sie das `else` also immer:

```v
struct AError {
    x int
}

fn (e AError) msg() string {
    return 'A'
}

fn (e AError) code() int {
    return 1
}

struct BError {
    y string
}

fn (e BError) msg() string {
    return 'B'
}

fn (e BError) code() int {
    return 2
}

fn make(n int) !int {
    if n == 0 {
        return AError{x: 1}
    }
    return BError{y: 'b'}
}

fn main() {
    make(1) or {
        match err {
            AError {
                println('A ${err.x}')
            }
        }
        println('after match')
    }
}
```
```output
after match
```

Nur `after match` wird ausgegeben: Der `BError` traf keinen Zweig und es wurde kein Fehler gemeldet.

## Einen eigenen Fehler weiterreichen

`or { return err }` reicht den Fehler unverändert weiter, Typ inklusive:

```v
struct MenuError {
    missing string
}

fn (e MenuError) msg() string {
    return 'no such dish: ${e.missing}'
}

fn (e MenuError) code() int {
    return 200
}

fn order(dish string) !string {
    if dish == 'pizza' {
        return 'one pizza'
    }
    return MenuError{
        missing: dish
    }
}

fn order_for_table(table string, dish string) !string {
    ordered := order(dish) or { return err }
    return 'table ${table}: ${ordered}'
}

fn main() {
    ok := order_for_table('4', 'pizza') or { 'failed' }
    bad := order_for_table('4', 'soup') or { err.msg() }
    println('${ok} / ${bad}')
}
```
```output
table 4: one pizza / no such dish: soup
```

## Tiefer gehen

**`code()` ist erforderlich.** Ein Struct mit nur `msg()` ist kein Fehler. Es zu `IError` zu casten gibt eine präzise Meldung - „`M` doesn't implement method `code` of interface `IError`" - während es aus einer `!T`-Funktion zurückzugeben nur sagt, dass es nicht als Ergebnistyp verwendet werden kann. Das Einbetten des leeren `Error`-Structs liefert ein `code()` von 0:

```v
struct ParseError {
    Error
    text string
}

fn (e ParseError) msg() string {
    return 'cannot parse "${e.text}"'
}

fn parse(s string) !int {
    if s == '' {
        return ParseError{text: s}
    }
    return s.int()
}

fn main() {
    parse('') or {
        println('${err.msg()} code=${err.code()}')
    }
}
```
```output
cannot parse "" code=0
```

**`str()` ist nicht `msg()`.** `IError.str()` gibt die Meldung zurück und hängt den Code an, wenn er positiv ist:

```v
struct QuotaError {
    used int
}

fn (e QuotaError) msg() string {
    return 'quota exceeded'
}

fn (e QuotaError) code() int {
    return 429
}

fn upload() !int {
    return QuotaError{
        used: 10
    }
}

fn main() {
    upload() or {
        println('msg: ${err.msg()}')
        println('str: ${err.str()}')
    }
}
```
```output
msg: quota exceeded
str: quota exceeded; code: 429
```

**`error()` gibt einen `MessageError` zurück, nicht den leeren `Error`.** `error('plain')` hat Code 0, und `err is Error` ist dafür falsch:

```v
fn main() {
    e := error('plain')
    println(e.msg())
    println(e.code())
    println(e is Error)
}
```
```output
plain
0
false
```

**Ein Fehler kann ein Enum tragen.** Der Code kann aus einem Feld abgeleitet werden, was den numerischen Code und die strukturierten Daten synchron hält:

```v
enum Stage {
    parse
    validate
}

struct PipelineError {
    stage Stage
    text  string
}

fn (e PipelineError) msg() string {
    return '${e.stage}: ${e.text}'
}

fn (e PipelineError) code() int {
    return int(e.stage) + 1
}

fn run(s string) !int {
    if s == '' {
        return PipelineError{
            stage: .parse
            text:  'empty input'
        }
    }
    return 1
}

fn main() {
    run('') or {
        println('${err.code()}: ${err.msg()}')
        if err is PipelineError {
            println('stage=${err.stage}')
        }
    }
}
```
```output
1: parse: empty input
stage=parse
```

## Häufige Fehler

| Fehler | Was passiert | Lösung |
|---|---|---|
| Ein Struct mit nur `msg()` | Kompilierfehler: Es implementiert `code()` nicht | `code()` ergänzen oder `Error` einbetten |
| `match err` ohne `else` | Nicht passende Fehler werden stillschweigend ignoriert | Immer `else` ergänzen |
| `err` als konkreten Typ behandeln | Es ist ein `IError` | `err is T` oder `match` verwenden |
| Daten in `error('...')` plattmachen | Die Struktur geht verloren | Das Struct zurückgeben |
| Erwarten, dass `str()` gleich `msg()` ist | `str()` hängt den Code an | `msg()` verwenden |

## Referenz

| Form | Bedeutung |
|---|---|
| `IError` | Das Fehler-Interface: `msg() string`, `code() int` |
| `error('message')` | Ein `MessageError` mit Code 0 |
| `error_with_code('message', code)` | Ein `MessageError` mit einem Code |
| `err.msg()`, `err.code()`, `err.str()` | Meldung, Code und Anzeigeform des Fehlers |
| `err is T` | Typprüfung; `err` ist im Zweig ein `T` |
| `match err { T { } else { } }` | Auf den Fehlertyp verteilen |
| `struct E { Error }` | Ein Standard-`code()` erben |

## Übungen

1. Schreiben Sie einen `ConfigError`, der den Pfad einer fehlenden Konfigurationsdatei trägt, und geben Sie ihn aus einer Funktion `load_config(path string) !` zurück.
2. Schreiben Sie `fn safe_div(a int, b int) ?int` und zwei Aufrufstellen: eine, die weiterreicht, und eine, die einen Standardwert einsetzt.
3. Machen Sie aus einer `!string`-Funktion eine `?string`-Funktion und notieren Sie, was sich an jeder Aufrufstelle ändert.
