# Option Type

An option is a value that may be absent: `?T` is either a `T` or `none`. V has
no `null`, so "there is nothing here" is a type the compiler makes you handle.
A map lookup that misses or a search that finds nothing returns an option.

## The basics

A function returning `?T` either returns a value or `none`:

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

The `or` block runs only when the result is `none`, and its last expression is
the fallback. Printing an option directly shows its wrapper: `Option(5)`.

## Making an option

Any expression can be turned into an option with a cast, and several standard
operations already return one - a map lookup, for example:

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

A struct field can be optional too, which is how a config expresses "not set":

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

## Unwrapping

Four forms cover most code. The first is a default:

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

The second leaves the function - `or { return }` in `main`, `or { return none }`
in another option function:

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

The third is the `if` guard, which unwraps only in its success branch:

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

The fourth propagates `none` to the caller with `?`:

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

`?` is only allowed in a function that itself returns an option.

## Going deeper

**`or` must produce the value type, or leave.** `x or { none }` is a compile
error: the block must provide an `int`, not `none`. Write `or { return none }`
when you want to propagate.

**An option is not a boolean.** `if x` where `x` is `?int` fails with "non-bool
type `?int` used as if condition". Use `if x != none`, an `if` guard, or `or`.

**`if x != none` unwraps only inside the branch.** Outside, `x` is an option
again:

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

The first line prints `6`; the second prints `Option(5)`, because the check did
not change the variable.

**`match` does not unwrap either.** A `none` arm works, but the `else` branch
still receives the option:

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

It prints `some Option(5)`. Prefer `or` or the `if` guard when you want the
unwrapped value.

**Options compare by value.** `==` and `!=` work between two options of the
same type, and against `none`:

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

**`?` and `!` are not interchangeable.** `?` propagates an option only; on a
result call it is deprecated ("propagating a Result like an Option is
deprecated, use `r(n)!`"). `!` on an option call is a compile error.

## Common mistakes

| Mistake | What happens | Fix |
|---|---|---|
| `x := f()` when `f` returns `?T` | Compile error: the call must have an `or` block or `?` | Add `or { ... }` or propagate |
| `if x` where `x` is `?int` | Compile error: non-bool type | `if x != none` or an `if` guard |
| `or { none }` | Compile error: the block must provide a `T` | `or { return none }` |
| `f()!` on an option function | Compile error: `!` propagates Results | `f()?` or `or` |
| `r()?` on a result function | Deprecation error | `r()!` |
| Using `x` as `int` after `if x != none` | It is still an option | Keep the use inside the branch |
| Assuming `match` `else` unwraps | It still holds the option | Use `or` or a guard |

## Reference

| Form | Meaning |
|---|---|
| `?T` | A `T` or `none` |
| `none` | The absent value |
| `?int(x)` | An explicit option value |
| `x or { fallback }` | Unwrap, or use the fallback |
| `x or { return none }` | Unwrap, or propagate |
| `x or { panic('message') }` | Unwrap, or abort |
| `x?` | Propagate `none` (caller returns `?T`) |
| `if x := f() { } else { }` | Unwrap in the success branch |
| `if x != none { }` | Check, unwrapped inside the branch |
| `m[key]` | A map lookup, already an option |
| `x == y`, `x == none` | Option equality |

## Exercises

1. Write `first_even(items []int) ?int` that returns the first even number, or
   `none`. Call it with a default and with `?` propagation.
2. Give a struct an optional field. Read it with `or`, assign `none`, read it
   again, and explain the two outputs.
3. Call a `?int` function from inside a `!int` function. Read the error, then
   fix it with an `or` block that returns an error.

## Next

[Result Type](ch09-02-result-type.md)
