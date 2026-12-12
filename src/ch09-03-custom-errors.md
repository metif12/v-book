# Custom Errors

V's error type is the interface `IError`: anything with `msg() string` and
`code() int` is an error. A library can return a structured error that carries
data instead of a sentence, and the caller can decide what a specific failure
means without matching on the message.

## The basics

Any type that implements both methods is an error:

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

A function that can fail returns a result: `!` for a result with no success
value, or `!T` for a result that carries one.

## Reading the error's data

A custom error is a normal struct value returned from a `!` function. Because
it is a struct, the caller can read its fields after a type check:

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

`err is RangeError` checks the dynamic type and unwraps `err` to it inside the
branch.

## Matching on an error type

`match` is the multi-way version of `is`:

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

Unlike a `match` on a sum type, the compiler does not know every error type a
function can return - `err` is an `IError` interface. A `match` without `else`
silently does nothing for an unmatched error, so always write the `else`:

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

Only `after match` is printed: the `BError` matched no arm and no error was
reported.

## Propagating a custom error

`or { return err }` forwards the error unchanged, type included:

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

## Going deeper

**`code()` is required.** A struct with only `msg()` is not an error. Casting
it to `IError` gives a precise message - "`M` doesn't implement method `code` of
interface `IError`" - while returning it from a `!T` function only says it
cannot be used as the result type. Embedding the empty `Error` struct supplies
a `code()` of 0:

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

**`str()` is not `msg()`.** `IError.str()` returns the message and appends the
code when it is positive:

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

**`error()` returns a `MessageError`, not the empty `Error`.**
`error('plain')` has code 0, and `err is Error` is false for it:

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

**An error can carry an enum.** The code can be derived from a field, which
keeps the numeric code and the structured data in sync:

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

## Common mistakes

| Mistake | What happens | Fix |
|---|---|---|
| A struct with only `msg()` | Compile error: it does not implement `code()` | Add `code()`, or embed `Error` |
| `match err` without `else` | Unmatched errors are silently ignored | Always add `else` |
| Treating `err` as a concrete type | It is an `IError` | Use `err is T` or `match` |
| Flattening data into `error('...')` | The structure is lost | Return the struct |
| Expecting `str()` to equal `msg()` | `str()` appends the code | Use `msg()` |

## Reference

| Form | Meaning |
|---|---|
| `IError` | The error interface: `msg() string`, `code() int` |
| `error('message')` | A `MessageError` with code 0 |
| `error_with_code('message', code)` | A `MessageError` with a code |
| `err.msg()`, `err.code()`, `err.str()` | The error's message, code, and display form |
| `err is T` | Type test; `err` is a `T` inside the branch |
| `match err { T { } else { } }` | Dispatch on the error type |
| `struct E { Error }` | Inherit a default `code()` |

## Exercises

1. Write a `ConfigError` that carries the path of a missing config file, and
   return it from a `load_config(path string) !` function.
2. Write `fn safe_div(a int, b int) ?int` and two call sites: one that
   propagates, one that substitutes a default.
3. Turn a `!string` function into a `?string` one and note what changes at
   each call site.
