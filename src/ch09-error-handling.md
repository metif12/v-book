# Chapter 9: Error Handling

In most languages a failure is an exception: it unwinds the stack and can land
anywhere. In V a failure is a value, and the caller has to deal with it. There
are two shapes:

- **Option** `?T` - either a `T` or `none`. Use it when the only useful answer
  is "there is nothing".
- **Result** `!T` - either a `T` or an error. Use it when something went wrong
  and the caller may want to know why.

The compiler tracks both, so you cannot use a failing call's value without
handling or propagating it. This chapter covers the two types, the `or` block
that handles them, and how to define your own error types. Its three sections
go into each part in detail.

## The basics

An option function returns a value or `none`:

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

A result function returns a value or an error:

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

## Two shapes, one idea

| | Option `?T` | Result `!T` |
|---|---|---|
| Success value | the `T` | the `T` |
| Failure value | `none` | an `IError` |
| Propagate with | `?` | `!` |
| Handle with | `or { }`, `if` guard | `or { }`, `if` guard |

The handling syntax is the same for both. What differs is the failure value:
`none` carries no information, an error carries a message and a code.

## Handling a failure

`or { }` is the workhorse. The block runs only on failure, and its last
expression is the fallback value:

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

The block can also leave the function instead of producing a value:

- `or { return }` - give up, in a function with no return value.
- `or { return none }` - turn the failure into `none`, in a `?T` function.
- `or { return err }` - forward the failure unchanged, in a `!T` function.
- `or { panic(err) }` - abort, when the failure is not recoverable.

An `if` guard unwraps on success and gives the failure its own branch:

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

## Propagating

Inside an option function, `?` after a call returns `none` upward. Inside a
result function, `!` returns the error upward:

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

`?` only propagates an option and `!` only propagates a result. The compiler
checks that the caller returns the matching type.

## Going deeper

- **`err` has a scope.** It exists only inside an `or` block or the `else`
  branch of an `if` guard. It is an `IError`, with `msg()` and `code()`.
- **`main` cannot fail.** `fn main() !` is a compile error ("function `main`
  cannot return values"), so handle the result in `main`.
- **Options are not booleans.** `if x` where `x` is `?int` is a compile error;
  use `if x != none`, an `if` guard, or `or`.
- **`match` does not unwrap.** In `match opt { none { } else { } }` the
  `else` branch still holds the option, not the value.
- **Channels can carry a failure.** `ch.close(error('producer stopped'))`
  makes `<-ch or { }` expose that error as `err` once the buffer is drained.

A failure you cannot handle is a programmer error, and `panic` is the right
tool for it: an impossible state, a broken invariant. Return an error for
everything a caller could reasonably recover from: a missing file, bad input,
a failed request. Standard library I/O returns errors; reserve `panic` for
states that should never happen.

## Common mistakes

| Mistake | What happens | Fix |
|---|---|---|
| `x := f()` when `f` returns `!T` or `?T` | Compile error: the call must have an `or` block or `!`/`?` | Add `or { ... }` or propagate |
| Discarding a result as a statement | Warning: it should have an `or` block or `!` | Handle it |
| `if x` where `x` is `?int` | Compile error: non-bool type `?int` used as if condition | `if x != none`, or an `if` guard |
| `or { none }` | Compile error: the `or` block must provide a value of type `T` | `or { return none }` |
| `r()?` on a Result | Deprecation error: propagating a Result like an Option | Use `r()!` |
| `o()!` on an Option | Compile error: to propagate a Result, the call must return a Result | Use `o()?` or `or` |
| `fn main() !` | Compile error: `main` cannot return values | Handle the error inside `main` |
| Using `err` outside `or`/`else` | Undefined name | Move the code into the block |

## Reference

| Form | Meaning |
|---|---|
| `?T` | Option: a `T` or `none` |
| `!T` | Result: a `T` or an `IError` |
| `!` | Result with no success value |
| `none` | The absence of a value |
| `error('message')` | An error value with a message |
| `error_with_code('message', code)` | An error value with a message and a code |
| `x or { fallback }` | Unwrap, or run the block |
| `x?` | Propagate `none` (caller returns `?T`) |
| `x!` | Propagate the error (caller returns `!T`) |
| `if x := f() { } else { }` | Unwrap in the success branch |
| `if x != none { }` | Check an option, unwrapped inside the branch |
| `err` | The failure inside `or`/`else` |
| `err.msg()`, `err.code()` | The error's message and code |

## Exercises

1. Write `half(n int) ?int` that returns `none` for an odd `n`. Call it once
   with `or { 0 }` and once with `or { return }`.
2. Write `read_text(path string) !string` around `os.read_file`. Call it with
   `or { panic(err) }` and with a fallback string.
3. Call a `!int` function from inside a `?int` function. Read the compiler
   error, then fix it with `or { return none }`.

The rest of this chapter covers each piece in turn:
[Option Type](ch09-01-option-type.md), [Result Type](ch09-02-result-type.md),
and [Custom Errors](ch09-03-custom-errors.md).
