# Struct Internals

## Printing and comparing

`println` prints a struct field by field, and two structs of the same type
compare with `==`:

```v
struct Point {
    x int
    y int
}

fn main() {
    a := Point{x: 1, y: 2}
    b := Point{x: 1, y: 2}
    println(a)
    println(a == b)
    println(a == Point{x: 1, y: 3})
}
```
```output
Point{
    x: 1
    y: 2
}
true
false
```

A struct with a `str()` method prints through it instead - see
[Methods](ch05-02-methods.md).

## Going deeper

### A struct assignment copies the fields, not the data behind them

Structs are value types: `b := a` copies every field. For scalar fields that
is a full copy, but array, map and string fields are headers pointing at
shared data, so the copy aliases the same buffer:

```v
struct Inner {
mut:
    n int
}

struct Holder {
mut:
    inner Inner
    items []int
}

fn main() {
    mut h := Holder{
        inner: Inner{n: 1}
        items: [1, 2]
    }
    mut h2 := h
    h2.inner.n = 99
    h2.items[0] = 99
    println(h.inner.n)
    println(h.items)
    println(h2.inner.n)
    println(h2.items)
}
```
```output
1
[99, 2]
99
[99, 2]
```

`h.inner.n` stays `1`, but `h.items` changes too. Clone the array field when
the copy must be independent: `h2.items = h.items.clone()`.

### Layout and attributes

Struct fields are padded for alignment, which is usually what you want and
occasionally what you must avoid when the struct crosses into C:

```v
@[packed]
struct Packed {
    a u8
    b u32
}

struct Unpacked {
    a u8
    b u32
}

fn main() {
    println(sizeof(Packed))
    println(sizeof(Unpacked))
}
```
```output
5
8
```

`@[packed]` removes the padding (`5` bytes instead of `8` here). Use it for
binary formats and C interop, where the layout is part of the contract.

A one-byte field is spelled `u8`: `byte` is not a type in current V, so
`b byte` fails with an unknown-type error.

A field name may be a keyword such as `type` - it is accepted in field
position:

```v
struct Employee {
    type string
    name string
}

fn main() {
    e := Employee{
        type: 'FTE'
        name: 'John'
    }
    println(e.type)
}
```
```output
FTE
```

### `@[noinit]`

`@[noinit]` on a struct blocks every literal from outside its module, so the
only way to get a value is a factory function. It is how a library enforces an
invariant during construction:

```v ignore
// in module sample
@[noinit]
pub struct Info {
pub:
    data string
}

pub fn new_info(data string) Info {
    return Info{data: data}
}

// in another module
import sample

fn main() {
    // info := sample.Info{data: 'x'} // error: declared with @[noinit]
    info := sample.new_info('x')
    println(info.data)
}
```

## Common mistakes

| Mistake | What happens | Fix |
|---|---|---|
| `p.x = 5` on a field declared `x int` | `` field `x` of struct `Point` is immutable `` | Declare the field under `mut:` and the variable `mut` |
| Missing a field marked `@[required]` | `` field `Request.id` must be initialized `` | Set it in the literal |
| Positional literal after reordering fields | Values land in the wrong fields, or a type error | Use named fields |
| Expecting a struct copy to deep-copy arrays | Both copies share the array buffer | Clone the field explicitly |
| Calling a `@[params]` function with no fields | Works only with `@[params]`; otherwise `` expected 1 argument, but got 0 `` | Add the attribute or pass one field |
| Assuming `@[packed]` is free | The layout is exactly the field sizes, with no alignment padding | Use it only for layout-sensitive data |

## Reference

| Form | Meaning |
|---|---|
| `T{field: value}` | Named literal |
| `T{value1, value2}` | Positional literal, declaration order |
| `T{}` | Every field set to its default or zero value |
| `&T{...}` | A reference to a struct value; the expression has type `&T` |
| `...other` | Copy every field of `other`, then override |
| `@[required]` | Field must be set in every literal |
| `@[params]` | Trailing struct argument may be omitted |
| `@[noinit]` | No literals outside the declaring module |
| `@[packed]` | No padding between fields |
| `struct { ... }` | Anonymous struct type |

## Exercises

1. Model a rectangle with `width` and `height`, give it a default of `1`, and print two instances that differ in one field.
2. Write `fn birthday(u User) User` using update syntax, then print the old and the new user.
3. Mark a field `@[required]`, confirm the empty literal fails, then build a valid one.

## Next

[Chapter 6: Enums and Sum Types](ch06-enums-and-sum-types.md)
