# Variables and Mutability

A variable is a name for a value. V gives you one kind of variable by default:
an immutable one. If a name should point at a new value later, you say so with
`mut`. That single rule - immutable unless marked - is the habit the language
asks for, and the compiler enforces it.

## The basics

`:=` declares a variable and gives it its first value. The type is inferred
from that value:

```v
fn main() {
    name := 'V'
    println(name)
}
```
```output
V
```

`name` is a `string`, because `'V'` is a string literal.

## Immutable by default

Trying to change it is a compile error:

```v ignore
fn main() {
    name := 'V'
    name = 'Go' // error: `name` is immutable, declare it with `mut` to make it mutable
}
```

The message names the variable and the fix. Add `mut` and the assignment is
allowed:

```v
fn main() {
    mut name := 'V'
    name = 'Go'
    println(name)
}
```
```output
Go
```

`mut` is not a type - `name` is still a `string`. It is a permission checked
at compile time, and it costs nothing at run time.

## Counters and compound assignment

```v
fn main() {
    mut count := 0
    count = count + 1
    count++        // the same as count += 1
    count += 10
    println(count)
}
```
```output
12
```

## Declaration and assignment are different

`:=` declares a name; `=` assigns a new value to a name that already exists.
Declaring the same name twice is an error, and V does not let an inner block
shadow an outer name either:

```v ignore
fn main() {
    x := 1
    x := 2 // error: redefinition of `x`
}
```

```v ignore
fn main() {
    x := 1
    if x > 0 {
        x := 2 // error: redefinition of `x`
    }
}
```

Use a different name, or assign with `=`:

```v
fn main() {
    x := 1
    if x > 0 {
        y := 2
        println(y)
    }
    println(x)
}
```
```output
2
1
```

## Several variables at once

`:=` and `=` both work on several names, which makes a swap a one-liner. Each
name that will change needs its own `mut`:

```v
fn main() {
    mut a, mut b := 1, 2
    println('${a} ${b}')
    a, b = b, a
    println('${a} ${b}')
}
```
```output
1 2
2 1
```

## Discarding a value

`_` is the blank identifier: it accepts a value you do not need, most often one
of several return values.

```v
fn min_max(a int, b int) (int, int) {
    if a < b {
        return a, b
    }
    return b, a
}

fn main() {
    _, high := min_max(3, 7)
    println(high)
}
```
```output
7
```

## Inference and explicit conversion

Literals have a default type: `42` is `int`, `3.14` is `f64`, `'hi'` is
`string`, `true` is `bool`. V never converts between them implicitly - when you
need another type, convert explicitly:

```v
fn main() {
    a := 42        // int
    b := f64(a)    // explicit conversion
    c := int(3.9)  // 3: conversion truncates
    println('${a} ${b} ${c}')
}
```
```output
42 42.0 3
```

`int` is the machine word: 8 bytes on a 64-bit build, 4 on a 32-bit one. See
[Data Types](ch03-02-data-types.md) for every primitive type.

## Constants

`const` names a value fixed at compile time. Constants are declared outside
functions and are never mutable:

```v
const max_players = 8
const greeting = 'hello'

fn main() {
    println('${greeting}, up to ${max_players} players')
}
```
```output
hello, up to 8 players
```

## Global variables

V allows no global variables by default. A low-level program opts in with the `-enable-globals` flag, and declares them inside a `__global` block:

```v ignore
__global (
	counter int
	label   string = 'v'
)

fn main() {
	counter++
	println(label)
}
```

Globals are shared by every thread, so they need the care of any shared state: `shared` declarations with `lock` blocks, atomics, or a mutex. Ordinary code should pass values as arguments instead.

## Static variables

A `static` variable is a global with a narrow scope: it lives inside one `@[unsafe]` function, is initialized once, and keeps its value between calls:

```v
@[unsafe]
fn counter() int {
	mut static n := 0
	n++
	return n
}

fn main() {
	println(unsafe { counter() }) // 1
	println(unsafe { counter() }) // 2
}
```

Statics need no `-enable-globals` flag, since only that one function can touch them. They exist mostly so C code can be translated; a struct field or a parameter is usually clearer.

## Going deeper: what a variable holds

Assignment behaves differently for two groups of types:

- **Value types** - `int`, `f64`, `bool`, `rune`, structs, fixed-size arrays:
  `b := a` copies the value. Changing `b` cannot change `a`.
- **Reference-like types** - `string`, arrays, maps, channels: the variable is
  a small header pointing at shared data. `b := a` copies the header, not the
  data, so both names see the same buffer. Use `.clone()` for an independent
  copy.

```v
fn main() {
    mut a := [1, 2, 3]
    mut b := a          // the same buffer
    b[0] = 99
    println(a)          // [99, 2, 3]
    mut c := a.clone()  // an independent copy
    c[1] = 7
    println(a)          // [99, 2, 3]
    println(c)          // [99, 7, 3]
}
```
```output
[99, 2, 3]
[99, 2, 3]
[99, 7, 3]
```

This matters when an array is passed to a function or stored in a struct. The
full picture, including when V copies and when it shares, is in
[Chapter 4: Ownership and Memory](ch04-ownership-and-memory.md).

An unused variable is only a warning, but the warning is worth fixing - it
usually means a typo:

```v
fn main() {
    unused := 1
}
```

One more thing that surprises people coming from other languages: integer
overflow wraps silently instead of panicking. `i64`'s maximum plus one is
`i64`'s minimum.

## Common mistakes

| Mistake | What the compiler says | Fix |
|---|---|---|
| Assigning to a non-`mut` variable | `` `x` is immutable, declare it with `mut` to make it mutable `` | Write `mut x := ...` |
| Declaring a name twice | `` redefinition of `x` `` | Assign with `=`, or pick a new name |
| Mixing `int` and `f64` | A mismatched-types error | Convert explicitly: `f64(n)` |
| Expecting `:=` to reassign | `` redefinition of `x` `` | Use `=` |

## Exercises

1. Declare `mut score := 10`, add 5, double it, then print it.
2. Swap two numbers in one statement without a third variable.
3. Predict what `println(int(2.9))` prints, then check it.

## Next

[Data Types](ch03-02-data-types.md)
