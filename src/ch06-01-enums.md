# Enums

An enum is a type with a fixed set of named values. It turns a set of
constants into a type the compiler can check, so a function that takes a
`Color` cannot be handed a weekday. Each variant has an integer value under
the hood, which makes enums cheap, hashable and easy to convert.

## Declaring an enum

```v
enum Direction {
    up
    down
    left
    right
}

fn turn(d Direction) Direction {
    return match d {
        .up { .right }
        .right { .down }
        .down { .left }
        .left { .up }
    }
}

fn main() {
    mut steps := Direction.up
    println(steps)
    steps = turn(steps)
    println(steps)
    println(int(steps))
}
```
```output
up
right
3
```

Inside a `match` branch, `.up` means `Direction.up` - the type is already
known from the value being matched. The shorthand also works in assignments
when the target type is known (`steps = .left`).

## Values and conversion

By default the first variant is `0` and each following one is one more, so an
enum converts to `int`:

```v
enum HttpStatus {
    ok        = 200
    not_found = 404
    failure   = 500
}

fn main() {
    println(int(HttpStatus.ok))
    println(HttpStatus.not_found)
    println(int(HttpStatus.not_found))
}
```
```output
200
not_found
404
```

After an explicit value, the numbering continues from it:

```v
enum Code {
    a = -1
    b
    c = 10
    d
}

fn main() {
    println('${int(Code.a)} ${int(Code.b)} ${int(Code.c)} ${int(Code.d)}')
}
```
```output
-1 0 10 11
```

`b` is `0` (one after `-1`) and `d` is `11` (one after `10`).

`E.from(n)` goes the other way and returns a result, because not every integer
is a variant:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := Color.from(1) or {
        println('bad value')
        return
    }
    println(c)
    fallback := Color.from(9) or { Color.red }
    println(fallback)
}
```
```output
green
red
```

`from` fails with `invalid value` for an out-of-range number.

## `str()` and custom names

`str()` returns the variant's identifier as a string, and `println` uses it:

```v
enum Theme {
    light
    dark
}

fn main() {
    println(Theme.light)
    println(Theme.dark.str())
}
```
```output
light
dark
```

Defining your own `str()` method replaces that default:

```v
enum Color {
    red
    green
    blue
}

fn (c Color) str() string {
    return match c {
        .red { 'RED' }
        .green { 'GREEN' }
        .blue { 'BLUE' }
    }
}

fn main() {
    println(Color.red)
    println('${Color.green}')
}
```
```output
RED
GREEN
```

## Underlying integer types

By default the underlying type is `int`. `as` picks a narrower one, which
shrinks the value's size:

```v
enum Small as u8 {
    a
    b
    c
}

fn main() {
    println(sizeof(Small))
    println(int(Small.c))
    println(Small.b)
}
```
```output
1
2
b
```

## Flag enums

`@[flag]` makes the variants bit flags - values `1`, `2`, `4`, ... - so they
combine with `|` and test with `&` or `.has()`:

```v
@[flag]
enum Permission {
    read
    write
    exec
}

fn main() {
    p := Permission.read | Permission.exec
    println(p)
    println(p.has(.read))
    println(p.has(.write))
    println(int(p))
}
```
```output
Permission{.read | .exec}
true
false
5
```

Flags are ideal for option sets that travel as one integer.

## Enums as map keys

Enums are hashable, so they work well as map keys - a table of states, or a
label per option:

```v
enum Theme {
    light
    dark
}

fn main() {
    labels := {
        Theme.light: 'Light'
        Theme.dark:  'Dark'
    }
    println(labels[Theme.dark])
    println(labels[Theme.light])
}
```
```output
Dark
Light
```

## Going deeper

### Values must be unique

Two variants with the same value are a compile error:

```v ignore
enum Dup {
    x = 1
    y = 1 // error: enum value `1` already exists
}
```

The compiler suggests `@[_allow_multiple_values]` when duplicates are
deliberate - for example aliases of the same state - but use it sparingly,
because `str()` and `from()` can only name one of the duplicates.

### Only equality is defined

`==` and `!=` work on enums; ordering does not:

```v ignore
enum Color {
    red
    green
}

fn main() {
    println(Color.red < Color.green) // error: only `==` and `!=` are defined on `enum`
}
```

Convert with `int()` when you need to compare or do arithmetic.

### Casting an integer to an enum is unsafe

`E.from(n)` is checked; a raw cast is not, and V requires you to say so:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := unsafe { Color(2) }
    println(c)
}
```
```output
blue
```

### Enum matches are not checked for exhaustiveness

Unlike a match on a sum type, a match on an enum does not have to cover every
variant. If the value hits no branch, the result is undefined - often the zero
value, sometimes worse. Always cover every variant, or add `else`.

## Common mistakes

| Mistake | What happens | Fix |
|---|---|---|
| Two variants with the same value | `` enum value `1` already exists `` | Give each a unique value, or opt in with `@[_allow_multiple_values]` |
| `Color.red < Color.green` | `` only `==` and `!=` are defined on `enum` `` | Compare `int(a) < int(b)` |
| `Color(2)` without `unsafe` | `` casting numbers to enums, should be done inside `unsafe{}` blocks `` | Use `Color.from(2)` |
| A non-exhaustive `match` on an enum | Compiles; unmatched values produce an undefined result | List every variant or add `else` |
| Expecting `str()` to return a custom label | It returns the identifier unless you override it | Define `fn (e E) str() string` |

## Reference

| Form | Meaning |
|---|---|
| `enum E { a b c }` | Variants with values `0`, `1`, `2` |
| `enum E { a = 10 b }` | Explicit and continued values |
| `enum E as u8` | Narrower underlying integer type |
| `@[flag] enum E` | Bit flags: `1`, `2`, `4`, ... |
| `E.a` / `.a` | Qualified / shorthand variant |
| `int(e)` | The underlying integer |
| `e.str()` | The variant name, or your override |
| `E.from(n)` | `!E` from an integer |
| `unsafe { E(n) }` | Unchecked cast from an integer |

## Exercises

1. Model a traffic light as an enum with a `next()` method that cycles red, green, yellow.
2. Write an enum for the days of the week with a method `is_weekend() bool`.
3. Give a `@[flag]` enum of permissions values `read`, `write`, `exec`; combine two and test each with `has()`.

## Next

[Sum Types](ch06-02-sum-types.md)
