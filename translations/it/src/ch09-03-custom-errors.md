# Errori Personalizzati

Il tipo di errore di V è l'interfaccia `IError`: qualsiasi cosa con `msg() string` e
`code() int` è un errore. Una libreria può restituire un errore strutturato che porta
dati invece di una frase, e il chiamante può decidere cosa significa un fallimento specifico
senza fare match sul messaggio.

## Le basi

Qualsiasi tipo che implementa entrambi i metodi è un errore:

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

Una funzione che può fallire restituisce un result: `!` per un result senza valore di
successo, o `!T` per un result che ne porta uno.

## Leggere i dati dell'errore

Un errore personalizzato è un normale valore struct restituito da una funzione `!`. Poiché
è una struct, il chiamante può leggere i suoi campi dopo un controllo di tipo:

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

`err is RangeError` controlla il tipo dinamico e scompatta `err` ad esso dentro il
ramo.

## Fare match su un tipo di errore

`match` è la versione multipla di `is`:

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

A differenza di un `match` su un tipo sum, il compilatore non conosce ogni tipo di errore che una
funzione può restituire - `err` è un'interfaccia `IError`. Un `match` senza `else`
non fa silenziosamente nulla per un errore non gestito, quindi scrivi sempre l'`else`:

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

Viene stampato solo `after match`: il `BError` non ha trovato nessun ramo e nessun errore è stato
riportato.

## Propagare un errore personalizzato

`or { return err }` inoltra l'errore invariato, tipo incluso:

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

## Approfondimento

**`code()` è obbligatorio.** Una struct con solo `msg()` non è un errore. Castarla
a `IError` dà un messaggio preciso - "`M` doesn't implement method `code` of
interface `IError`" - mentre restituirla da una funzione `!T` dice solo che
non può essere usata come tipo di result. Incorporare la struct vuota `Error` fornisce
un `code()` di 0:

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

**`str()` non è `msg()`.** `IError.str()` restituisce il messaggio e aggiunge il
codice quando è positivo:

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

**`error()` restituisce un `MessageError`, non l'`Error` vuoto.**
`error('plain')` ha codice 0, e `err is Error` è falso per esso:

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

**Un errore può portare un enum.** Il codice può essere derivato da un campo, il che
tiene sincronizzati il codice numerico e i dati strutturati:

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

## Errori comuni

| Errore | Cosa succede | Correzione |
|---|---|---|
| Una struct con solo `msg()` | Errore di compilazione: non implementa `code()` | Aggiungi `code()`, o incorpora `Error` |
| `match err` senza `else` | Gli errori non gestiti vengono ignorati silenziosamente | Aggiungi sempre `else` |
| Trattare `err` come un tipo concreto | È un `IError` | Usa `err is T` o `match` |
| Appiattire i dati in `error('...')` | La struttura va persa | Restituisci la struct |
| Aspettarsi che `str()` sia uguale a `msg()` | `str()` aggiunge il codice | Usa `msg()` |

## Riferimento

| Forma | Significato |
|---|---|
| `IError` | L'interfaccia di errore: `msg() string`, `code() int` |
| `error('message')` | Un `MessageError` con codice 0 |
| `error_with_code('message', code)` | Un `MessageError` con un codice |
| `err.msg()`, `err.code()`, `err.str()` | Il messaggio, il codice e la forma visuale dell'errore |
| `err is T` | Test di tipo; `err` è un `T` dentro il ramo |
| `match err { T { } else { } }` | Dispatch sul tipo di errore |
| `struct E { Error }` | Eredita un `code()` predefinito |

## Esercizi

1. Scrivi un `ConfigError` che porta il percorso di un file di configurazione mancante, e
   restituiscilo da una funzione `load_config(path string) !`.
2. Scrivi `fn safe_div(a int, b int) ?int` e due punti di chiamata: uno che
   propaga, uno che sostituisce un default.
3. Trasforma una funzione `!string` in una `?string` e annota cosa cambia a
   ogni punto di chiamata.
