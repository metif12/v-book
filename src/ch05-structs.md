# Chapter 5: Structs

A struct is a named group of fields: one new type built from existing ones. It
is how V models a point, a user, a config or a tree node, and it is the shape
most of a program's data takes. V has no classes - structs hold the data, and
methods are functions attached to a type - so this chapter covers the whole
object story: defining structs, giving them methods, composing them by
embedding, and controlling what other modules can see.

## The basics

A struct declaration lists fields as `name type`, and a struct literal fills
them by name:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 10, y: 20}
    println('(${p.x}, ${p.y})')
    println(p)
}
```
```output
(10, 20)
Point{
    x: 10
    y: 20
}
```

Fields are read with a dot. There is also a positional form, `Point{10, 20}`,
which follows the declaration order - useful for short types, risky once the
order changes.

Struct fields are immutable by default, and so is the variable holding the
struct. Changing a field takes `mut` in both places:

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

`mut:` is a section header: every field below it is mutable on a `mut`
instance. `pub:`, `pub mut:` and inline forms like `pub mut d int` control
visibility and are covered in [Access Modifiers](ch05-04-access-modifiers.md).

## Methods

A method is a function whose first parameter is its receiver:

```v
struct Point {
    x int
    y int
}

fn (p Point) distance_sq() int {
    return p.x * p.x + p.y * p.y
}

fn (p Point) str() string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := Point{x: 3, y: 4}
    println(p.distance_sq())
    println(p)
}
```
```output
25
(3, 4)
```

A value receiver works on a copy; a `mut` receiver can change the original.
`str()` is special: `println` and string interpolation call it, which is why
`p` prints as `(3, 4)` instead of the default field dump. The details, including
pointer receivers, are in [Methods](ch05-02-methods.md).

## Embedded structs

Embedding puts a struct inside another without a field name. The inner type's
fields and methods are promoted to the outer one:

```v
struct Point {
    x int
    y int
}

struct Circle {
    Point
    radius f64
}

fn main() {
    c := Circle{
        Point: Point{x: 0, y: 0}
        radius: 5.0
    }
    println('(${c.x}, ${c.y}) r=${c.radius}')
}
```
```output
(0, 0) r=5.0
```

This is composition, not inheritance: there is no virtual dispatch, and a
`Circle` is not a `Point`. See [Embedded Structs](ch05-03-embedded-structs.md).

## Access modifiers

Fields are private to their module by default. `pub` makes a field readable
from other modules, and `pub mut` makes it readable but still writable only
inside the parent module:

```v
struct User {
    name string
pub:
    age int
pub mut:
    email string
}

fn main() {
    mut u := User{name: 'Alice', age: 30, email: 'a@example.com'}
    u.email = 'b@example.com'
    println('${u.name} ${u.age} ${u.email}')
}
```
```output
Alice 30 b@example.com
```

The full matrix, plus visibility of methods and declarations, is in
[Access Modifiers](ch05-04-access-modifiers.md).

## Going deeper: a struct copy is shallow

Assigning a struct copies its fields. Scalar fields are copied outright, but
array, map and string fields are headers pointing at shared data, so the copy
shares that data:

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
}
```
```output
1
[99, 2]
```

`h.inner.n` stays `1` (the inner struct was copied), while `h.items` changes
(the array buffer is shared). This is the same value-versus-reference split as
plain variables, described in
[Variables and Mutability](ch03-01-variables.md).

Struct declarations also accept attributes that change how literals are built
or how the type is laid out. The most common ones are `@[required]` (a field
must be set in every literal), `@[params]` (a trailing struct argument can be
omitted), `@[noinit]` (the type cannot be constructed outside its module) and
`@[packed]` (no padding between fields, for C interop). Each is demonstrated on
[Defining Structs](ch05-01-defining-structs.md).

## In this chapter

| Page | What it covers |
|---|---|
| [Defining Structs](ch05-01-defining-structs.md) | Declarations, literals, defaults, update syntax, attributes |
| [Methods](ch05-02-methods.md) | Receivers, `str()`, pointer receivers, chaining |
| [Embedded Structs](ch05-03-embedded-structs.md) | Field and method promotion, name clashes |
| [Access Modifiers](ch05-04-access-modifiers.md) | `pub`, `mut`, `pub mut`, module boundaries |
| [Struct Internals](ch05-06-struct-internals.md) | |

## Common mistakes

| Mistake | What happens | Fix |
|---|---|---|
| `p.x = 5` on a field declared `x int` | `` field `x` of struct `Point` is immutable `` | Declare the field under `mut:` and the variable `mut` |
| Changing a field through a non-`mut` variable | The variable is immutable | Write `mut p := ...` |
| Assuming a struct copy deep-copies arrays | Both copies share the array buffer | Clone the field: `h2.items = h.items.clone()` |
| Treating embedding as inheritance | A `Circle` is not accepted where `Point` is expected | Pass `c.Point`, or use an interface |
| Positional literal after reordering fields | Values land in the wrong fields, or a type error | Use named fields: `Point{x: 1, y: 2}` |

## Exercises

1. Model a `Book` with `title`, `author` and a `tags []string` field, then print it with a `str()` method.
2. Give a `Counter` struct an `increment()` method with a `mut` receiver and call it three times.
3. Embed a `Timestamp` struct in a `Note`, then call the promoted method through the `Note`.

## Next

[Chapter 6: Enums and Sum Types](ch06-enums-and-sum-types.md)
