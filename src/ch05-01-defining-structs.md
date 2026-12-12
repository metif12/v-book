# Defining Structs

A struct groups related values under one name. It is V's way of making a new
type that carries data, and it is the shape most of a program's data takes.
This page covers the declaration itself: fields, literals, defaults, update
syntax, and the attributes that change how a struct is built or laid out.

## The basics

A declaration lists fields as `name type`:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 1, y: 2}
    println(p)
    println('${p.x}, ${p.y}')
}
```
```output
Point{
    x: 1
    y: 2
}
1, 2
```

A literal can also be positional - values follow declaration order - and an
empty literal fills every omitted field with its default:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 1, y: 2}
    q := Point{3, 4}
    empty := Point{}
    println(p)
    println(q)
    println(empty)
}
```
```output
Point{
    x: 1
    y: 2
}
Point{
    x: 3
    y: 4
}
Point{
    x: 0
    y: 0
}
```

Positional literals are compact, but they silently break when a field is
reordered or inserted. Use named fields for anything longer than a pair.

Fields are immutable by default, even through a `mut` variable. To assign to a
field, the field itself must be declared under `mut:` (or with an inline
`mut`), and the variable must be `mut`:

```v
struct Counter {
mut:
    value int
}

fn main() {
    mut c := Counter{value: 1}
    c.value++
    println(c.value)
}
```
```output
2
```

## Default values

A field default is written in the declaration and applies whenever a literal
does not set that field:

```v
struct Options {
mut:
    verbose bool   = true
    retries int    = 3
    label   string = 'default'
}

fn main() {
    o := Options{}
    println('${o.verbose} ${o.retries} ${o.label}')
    custom := Options{
        retries: 0
        label:   'custom'
    }
    println('${custom.verbose} ${custom.retries} ${custom.label}')
}
```
```output
true 3 default
true 0 custom
```

Without a default, a field gets its type's zero value: `0`, `false`, `''`,
`[]int{}` and so on. That is why `Point{}` compiles even though it names no
fields.

## Required fields

`@[required]` removes that convenience: the field must be set in every literal.

```v ignore
struct Request {
    id int @[required]
}

fn main() {
    r := Request{} // error: field `Request.id` must be initialized
}
```

```v
struct Request {
    id int @[required]
}

fn main() {
    r := Request{id: 1}
    println(r)
}
```
```output
Request{
    id: 1
}
```

## Nested literals

A field whose type is another struct is filled with another literal. The
inner field name is written on the left, the value on the right:

```v
struct Notes {
    count int
}

struct User {
    name  string
    notes Notes
}

fn main() {
    u := User{
        name:  'Ada'
        notes: Notes{
            count: 12
        }
    }
    println('${u.name} has ${u.notes.count} notes')
}
```
```output
Ada has 12 notes
```

`v fmt` aligns the field names of a literal, which is why the examples show
the colons in a column.

## Struct update syntax

`...u` copies every field of `u` into the new literal, then the fields listed
after it override what you want to change:

```v
struct User {
    name string
    age  int
}

fn birthday(u User) User {
    return User{
        ...u
        age: u.age + 1
    }
}

fn main() {
    u := User{name: 'Ada', age: 36}
    older := birthday(u)
    println(older)
}
```
```output
User{
    name: 'Ada'
    age: 37
}
```

This is V's substitute for optional constructor arguments: the source struct
supplies the boring fields, and the call site names only what changes.

## Trailing struct arguments

A struct marked `@[params]` can be passed as a trailing literal whose name and
braces are omitted:

```v
@[params]
struct ButtonConfig {
    text  string
    width int = 70
}

fn make_button(c ButtonConfig) string {
    return '${c.text}:${c.width}'
}

fn main() {
    println(make_button(text: 'OK', width: 100))
    println(make_button())
}
```
```output
OK:100
:70
```

Without `@[params]`, the last call would need at least one field:
`make_button(text: '')`. This is how V gets named and optional arguments
without adding them to the language.

## Reference literals and anonymous structs

`&T{...}` builds a struct value and yields a reference to it; field access
looks the same:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := &Point{x: 10, y: 20}
    println(p.x)
    println(typeof(p).name)
}
```
```output
10
&Point
```

A struct does not need a name when it is used once, for example as a
parameter or a field type:

```v
fn describe(p struct {
    x int
    y int
}) string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := struct {
        x int
        y int
    }{
        x: 3
        y: 4
    }
    println(describe(p))
}
```
```output
(3, 4)
```

They are convenient for one-off shapes; once the shape is reused, give it a
name.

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

[Methods](ch05-02-methods.md)
