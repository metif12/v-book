# Pattern Matching

`match` is V's multi-way branch. It compares a value against a list of
patterns, runs the first branch that fits, and - unlike a `switch` in many
languages - it is an expression, so the whole construct can produce a value.
It works on numbers, strings, runes, enums, options and sum types, which makes
it the natural companion to [Chapter 6](ch06-enums-and-sum-types.md).

## The basics

Each branch is a pattern followed by a block. `else` catches what no pattern
matched:

```v
fn grade(n int) string {
    return match n {
        0, 1, 2 { 'low' }
        3...5 { 'mid' }
        6...100 { 'high' }
        else { 'other' }
    }
}

fn main() {
    for n in [0, 4, 6, 101] {
        println('${n}: ${grade(n)}')
    }
}
```
```output
0: low
4: mid
6: high
101: other
```

Commas list several values for one branch, and `a...b` is an inclusive range:
`3...5` matches `3`, `4` and `5`. The `else` branch catches values the patterns
do not cover - without it, an unmatched `int` silently produces the zero
value.

The same form works on strings, and the matched branch's final expression is
the value of the whole `match`:

```v
fn shell(os_name string) string {
    return match os_name {
        'windows' { 'PowerShell' }
        'linux' { 'bash' }
        else { 'unknown' }
    }
}

fn main() {
    println(shell('windows'))
    println(shell('linux'))
    println(shell('plan9'))
}
```
```output
PowerShell
bash
unknown
```

## Matching on conditions

Matching `true` turns `match` into an `if - else if - else` chain:

```v
fn size(n int) string {
    return match true {
        n > 10 { 'big' }
        n > 3 { 'medium' }
        else { 'small' }
    }
}

fn main() {
    println(size(20))
    println(size(5))
    println(size(1))
}
```
```output
big
medium
small
```

This is the idiomatic way to write guarded branches - one condition per
branch, in priority order.

## Enums

For an enum, `.variant` is shorthand for `Enum.variant`, and branches read
like a state machine:

```v
enum Direction {
    north
    south
    east
    west
}

fn turn(d Direction) string {
    return match d {
        .north { 'turning north' }
        .south { 'turning south' }
        .east { 'turning east' }
        .west { 'turning west' }
    }
}

fn main() {
    println(turn(.north))
    println(turn(.west))
}
```
```output
turning north
turning west
```

## Sum types

Matching a sum type names the variant types. Inside a branch the value is
narrowed to that type:

```v
type Shape = Circle | Rect

struct Circle {
    radius f64
}

struct Rect {
    w f64
    h f64
}

fn area(s Shape) f64 {
    return match s {
        Circle {
            c := s
            3.14 * c.radius * c.radius
        }
        Rect { s.w * s.h }
    }
}

fn main() {
    println(area(Circle{radius: 2.0}))
    println(area(Rect{w: 2.0, h: 3.0}))
}
```
```output
12.56
6.0
```

There is no `else` here, and the compiler enforces that every variant is
covered: a missing branch is an error, and an unnecessary `else` is an error
too.

## Options

An optional value matches on `none`; everything else goes to `else`:

```v
fn maybe(n int) ?int {
    if n > 0 {
        return n
    }
    return none
}

fn main() {
    o := maybe(3)
    match o {
        none { println('none') }
        else { println('some value') }
    }
    if v := maybe(5) {
        println('unwrapped ${v}')
    } else {
        println('none')
    }
}
```
```output
some value
unwrapped 5
```

Inside the `else` branch `o` is still a `?int` - to use the value, unwrap it
with `if v := o { ... }` or `or`.

## Going deeper

### Ranges are inclusive and use three dots

`1...5` matches `1` through `5`. The exclusive form `1..5` is rejected:

```v ignore
fn main() {
    n := 3
    println(match n {
        1..5 { 'in' } // error: match only supports inclusive (`...`) ranges
        else { 'out' }
    })
}
```

Ranges work on `int` and `rune` (and constants of those types):

```v
fn classify(c rune) string {
    return match c {
        `a`...`z` { 'lower' }
        `A`...`Z` { 'upper' }
        `0`...`9` { 'digit' }
        else { 'other' }
    }
}

fn main() {
    for c in [`q`, `Q`, `5`, `!`] {
        println('${c} ${classify(c)}')
    }
}
```
```output
q lower
Q upper
5 digit
! other
```

### Enum matches are not checked, sum-type matches are

A `match` on an enum compiles even when a variant is missing. If that variant
shows up at runtime, the expression produces an undefined result - an empty
string in one run, a crash in another. Always list every variant or add
`else`.

A `match` on a sum type is checked at compile time, so the safe habit from
enums is unnecessary there - and `else` is forbidden once everything is
covered.

### Arrays match by contents

A pattern can be an array, and it compares element by element:

```v
fn main() {
    a := [1, 2]
    b := [1, 2]
    match a {
        b { println('same contents') }
        else { println('different') }
    }
    match [1, 2] {
        [1, 3] { println('wrong') }
        [1, 2] { println('right') }
        else { println('else') }
    }
}
```
```output
same contents
right
```

### What cannot be a pattern

- Struct literals: `Point{x: 1, y: 2}` is a syntax error in a match branch.
  Match a field instead, or use `if`.
- A value inside an option: `match o { 5 { ... } }` is rejected with
  `` match expression with Option type only checks against `none` ``. Unwrap
  first.
- `ok` / `err` branches for results: V has no such patterns. Handle a `!T`
  with `or { ... }` or `!`.

## Common mistakes

| Mistake | What happens | Fix |
|---|---|---|
| `1..5` in a branch | `` match only supports inclusive (`...`) ranges `` | Write `1...5` |
| Missing enum variant without `else` | Compiles; undefined result at runtime | Cover every variant or add `else` |
| Missing sum-type variant | `` match must be exhaustive `` | Add the branch |
| `else` on an exhaustive sum-type match | `` match expression is exhaustive, `else` is unnecessary `` | Remove `else` |
| Matching an option against a value | `` only checks against `none` `` | Unwrap with `if v := o` |
| `ok` / `err` in a match | `` undefined ident: `ok` `` | Use `or { ... }` or `!` |
| `Point{x: 1}` as a pattern | `` invalid expression: unexpected token `{` `` | Match `p.x`, or use `if` |

## Reference

| Pattern | Matches |
|---|---|
| `5` | An exact value |
| `1, 2` | Any of several values |
| `1...5` | An inclusive range |
| `'text'` | A string |
| `.variant` | An enum variant |
| `Type { ... }` | A sum-type variant, narrowed |
| `none` | An empty option |
| `else` | Anything not matched above |
| `match true { cond { ... } }` | Boolean conditions |

## Exercises

1. Write `fn season(month int) string` using ranges, with `else` for invalid months.
2. Match a `?string`: print `none` for the empty case and unwrap the value otherwise.
3. Extend `Shape` with a `Square` variant and handle it in both `area` and a new `match` that has no `else`.

## Next

[Structs, Enums and Match](ch06-04-by-example-structs-and-enums.md)
