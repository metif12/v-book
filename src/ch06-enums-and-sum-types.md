# Chapter 6: Enums and Sum Types

Two types for "one of a fixed set of things". An enum is one of a fixed set
of named constants - a color, a state, a direction. A sum type is one of a
fixed set of *types* - a shape that is either a circle or a rectangle, a value
that is either an int or a string. Both are checked types, and both pair
naturally with `match`, V's pattern-matching construct.

## Enums

An enum declares a set of variants. Each variant has an integer value, and
the compiler checks that a value of the enum type is one of them:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := Color.blue
    println(c)
    println(int(c))
    match c {
        .red { println('warm') }
        .green { println('cool') }
        .blue { println('cool') }
    }
}
```
```output
blue
2
cool
```

Inside a `match` branch, `.red` is shorthand for `Color.red`. Enums can also
carry explicit values (`ok = 200`), use a narrower integer base
(`enum Code as u8`), act as bit flags with `@[flag]`, and convert to and from
`int`. All of that is on [Enums](ch06-01-enums.md).

## Sum types

A sum type names a union of existing types:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn area(s Shape) f64 {
    return match s {
        Circle { 3.14 * s.radius * s.radius }
        Rectangle { s.width * s.height }
    }
}

fn main() {
    println(area(Circle{radius: 5.0}))
    println(area(Rectangle{width: 10.0, height: 20.0}))
}
```
```output
78.5
200.0
```

Inside a `Circle` branch, the compiler knows `s` is a `Circle`, so
`s.radius` is legal. That narrowing is the point: the match handles every
variant, and each branch sees the right type. The full story, including `is`
checks and `as` casts, is on [Sum Types](ch06-02-sum-types.md).

## Pattern matching

`match` compares a value against branches and runs the first that fits. It is
also an expression, so it can produce a value:

```v
fn describe(x ?int) string {
    if v := x {
        return 'value: ${v}'
    }
    return 'no value'
}

fn main() {
    println(describe(42))
    println(describe(none))
}
```
```output
value: 42
no value
```

`if v := x` unwraps an optional only when it has a value - one of several
pattern forms covered in [Pattern Matching](ch06-03-pattern-matching.md).

## Going deeper: exhaustiveness is not uniform

A match on a sum type must cover every variant, or the compiler rejects it. A
match on an enum is *not* checked the same way: leaving out a variant compiles,
and the unmatched value falls through to an undefined result. Always list
every enum variant, or add `else`. This asymmetry is easy to miss and is worth
remembering; it is demonstrated on
[Pattern Matching](ch06-03-pattern-matching.md).

## In this chapter

| Page | What it covers |
|---|---|
| [Enums](ch06-01-enums.md) | Variants, values, `from`, flags, underlying types |
| [Sum Types](ch06-02-sum-types.md) | Unions of types, `is`, `as`, methods, exhaustiveness |
| [Pattern Matching](ch06-03-pattern-matching.md) | `match` forms, ranges, options, guards via `match true` |
| [Structs, Enums and Match](ch06-04-by-example-structs-and-enums.md) | |

## Common mistakes

| Mistake | What happens | Fix |
|---|---|---|
| `match` on an enum without `else` and missing a variant | Compiles; the unmatched value produces an undefined result | Cover every variant or add `else` |
| `match` on a sum type without `else` and missing a variant | `` match must be exhaustive `` | Add the branch, or `else` |
| `s.radius` outside a `Circle` branch | `` field `radius` does not exist ... in these sumtype `Shape` variants `` | Narrow first with `match` or `is` |
| `Color(2)` cast from an int | `` casting numbers to enums, should be done inside `unsafe{}` blocks `` | Use `Color.from(2)` |
| `match` on an option against a value | `` only checks against none `` | Unwrap first: `if v := x { ... }` |

## Exercises

1. Model a traffic light as an enum with a `next()` method, and match on it.
2. Define `type Expr = int | string` and write `describe(e Expr) string`.
3. Write a match on an enum that omits a variant, then add `else` and explain the difference.

## Next

[Chapter 7: Modules and Packages](ch07-modules-and-packages.md)
