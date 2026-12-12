# Result Type

A result is a value that may carry a failure: `!T` is either a `T` or an error.
Unlike an exception, the error is an ordinary value returned to the caller, so
nothing unwinds the stack and nothing is thrown past your code. The compiler
makes you look at it.

## The basics

A function returning `!T` either returns a value or an error:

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

The `or` block runs on failure. Here the failure branch prints and returns, so
the success path can use `n` directly.

## The error value

Inside an `or` block the failure is available as `err`, an `IError` with a
message and a numeric code:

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

`error('message')` creates an error with code 0; `error_with_code` sets both.
Errors coming from the standard library often carry a code too - an `os` error
for a missing file has code 2.

A realistic failure path, with the message the parser produced:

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

## Handling a failure

The `or` block can produce the fallback value:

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

It can also leave the function: `or { return err }` forwards the failure
unchanged, and `or { panic(err) }` aborts.

An `if` guard unwraps on success, and its `else` branch has `err`:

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

## Propagating

`!` after a call returns the error to your caller:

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

`or { return err }` does the same thing explicitly, and is the idiom when you
need to run code in between:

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

## Going deeper

**A result can carry no value.** `!` alone means "may fail, nothing on
success" - the shape of a validation or a write:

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

**A result can carry several values.** `!(int, int)` is a pair or an error,
and `or` provides a pair:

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

**`main` cannot return a result.** `fn main() !` is a compile error: `main`
cannot return values. Handle the failure inside `main`.

**`?` and `!` are not interchangeable.** Using `?` on a result call is
deprecated - the compiler says "propagating a Result like an Option is
deprecated, use `r(n)!`". Using `!` on an option call is a compile error ("to
propagate a Result, the call must also return a Result type").

**Channels can report a failure on close.** `ch.close(error('...'))` stores an
error in the channel; once the buffer is drained, reading from it runs the `or`
block with that error in `err`:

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

## Common mistakes

| Mistake | What happens | Fix |
|---|---|---|
| `x := f()` when `f` returns `!T` | Compile error: the call must have an `or` block or `!` | Add `or { ... }` or `!` |
| Discarding a result as a statement | Warning: it should have an `or` block or `!` | Handle it |
| `r()?` on a Result | Deprecation error | `r()!` |
| `o()!` on an Option | Compile error: the call must return a Result | `o()?` or `or` |
| `fn main() !` | Compile error: `main` cannot return values | Handle the error in `main` |
| Using `err` outside `or`/`else` | Undefined name | Move the code inside the block |
| An `or` block with no value for a `!T` call | Compile error: the block must provide a `T` | Return a value, or `return`/`panic` |

## Reference

| Form | Meaning |
|---|---|
| `!T` | A `T` or an `IError` |
| `!` | May fail, no success value |
| `error('message')` | An error with code 0 |
| `error_with_code('message', code)` | An error with a code |
| `x or { fallback }` | Unwrap, or use the fallback |
| `x or { return err }` | Unwrap, or propagate |
| `x or { panic(err) }` | Unwrap, or abort |
| `x!` | Propagate the error (caller returns `!T`) |
| `if x := f() { } else { }` | Unwrap; `err` is available in `else` |
| `err.msg()`, `err.code()` | The error's message and code |
| `!(A, B)` | A result with several values |

## Exercises

1. Write `safe_div(a int, b int) !int` that returns
   `error('division by zero')` when `b == 0`. Handle it once with a default
   and once with `return err`.
2. Write a `!(int, int)` function and destructure it in an `or` block.
3. Open a channel, close it with `error('stopped')`, and print the message
   from the `or` block of a receive.

## Next

[Custom Errors](ch09-03-custom-errors.md)
