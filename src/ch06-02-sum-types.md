# Sum Types

A sum type is a type that holds exactly one of a fixed set of other types. It
is V's answer to "this value is either a circle or a rectangle" without
resorting to an interface or an untyped blob: the compiler knows every
possible variant, and a `match` can handle each one with the right fields.

## The basics

Declare a sum type with `type Name = A | B | C`:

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
    c := Circle{radius: 5.0}
    r := Rectangle{width: 10.0, height: 20.0}
    println(area(c))
    println(area(r))
}
```
```output
78.5
200.0
```

Passing a `Circle` where a `Shape` is expected converts implicitly. Inside the
`Circle` branch the compiler narrows `s` to `Circle`, so `s.radius` is legal.
The conversion can also be explicit: `Shape(c)`.

## `is` and `as`

`is` tests the variant, and inside an `if` it narrows the type:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn describe(s Shape) string {
    if s is Circle {
        return 'circle with radius ${s.radius}'
    }
    return 'rectangle'
}

fn main() {
    println(describe(Circle{radius: 2.0}))
    println(describe(Rectangle{width: 1.0, height: 2.0}))
}
```
```output
circle with radius 2.0
rectangle
```

`as` converts a sum value to a variant when you already know which one it is:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn main() {
    s := Shape(Circle{radius: 2.0})
    if s is Circle {
        c := s as Circle
        println(c.radius)
    }
}
```
```output
2.0
```

An `as` cast on the wrong variant is a runtime panic, not a compile error.
The panic reads `as cast: cannot cast main.Rectangle to main.Circle`. Prefer
`match` or an `is` check.

## Several variants in one branch

A branch can list more than one type when they are handled the same way:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn kind(s Shape) string {
    return match s {
        Circle, Rectangle { 'shape' }
    }
}

fn main() {
    println(kind(Circle{radius: 1.0}))
    println(kind(Rectangle{width: 1.0, height: 2.0}))
}
```
```output
shape
shape
```

The branch does not narrow to a single variant, so you cannot read
variant-specific fields inside it.

## Methods on a sum type

Methods attach to the sum type like any other type, and each one matches on
`self`:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn (s Shape) area() f64 {
    return match s {
        Circle { 3.14 * s.radius * s.radius }
        Rectangle { s.width * s.height }
    }
}

fn (s Shape) str() string {
    return match s {
        Circle { 'circle(${s.radius})' }
        Rectangle { 'rect(${s.width}x${s.height})' }
    }
}

fn main() {
    shapes := [Shape(Circle{radius: 1.0}), Shape(Rectangle{width: 2.0, height: 3.0})]
    for s in shapes {
        println('${s} area=${s.area()}')
    }
}
```
```output
circle(1.0) area=3.14
rect(2.0x3.0) area=6.0
```

## Primitives and arrays as variants

Variants do not have to be structs - any type works, including primitives,
arrays and references:

```v
type Value = int | string | []int

fn show(v Value) string {
    return match v {
        int { 'int ${v}' }
        string { 'string ${v}' }
        []int { 'ints ${v}' }
    }
}

fn main() {
    println(show(1))
    println(show('hi'))
    println(show([1, 2]))
}
```
```output
int 1
string hi
ints [1, 2]
```

## Unions

A `union` is a struct whose fields share one memory location - only one of them is valid at a time:

```v
union Value {
	i int
	f f64
}

fn main() {
	value := Value{i: 42}
	println(unsafe { value.i })
}
```

Its size is that of its largest member, which saves memory when a value is one of several shapes. Every access needs `unsafe`, because nothing tracks which member is valid - unlike a sum type, which tags the variant and checks it. Unions are mainly for C interop and low-level code; the safe equivalent is a sum type, `type Value = int | f64`.

## Going deeper

### Matches must be exhaustive

Every sum-type variant must appear in a `match`, or the compiler rejects it:

```v ignore
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width f64
}

fn area(s Shape) f64 {
    return match s {
        Circle { s.radius } // error: match must be exhaustive (add `Rectangle` or `else`)
    }
}
```

Once every variant is covered, adding `else` is itself an error: the compiler
says the match is exhaustive and `else` is unnecessary. Use `else` only while
some variant is genuinely unhandled.

### Equality and printing

Sum values compare with `==` and `!=` when their payloads do, and print as the
sum type wrapping the variant:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn main() {
    a := Shape(Circle{radius: 1.0})
    b := Shape(Circle{radius: 1.0})
    c := Shape(Rectangle{width: 1.0, height: 2.0})
    println(a == b)
    println(a == c)
    println(a)
}
```
```output
true
false
Shape(Circle{
    radius: 1.0
})
```

### A one-type `type` declaration is a distinct type

`type One = Circle` is not an alias: it is a new named type whose only variant
is `Circle`, and it prints as `One(Circle{...})`.

### Sum types can hold references

A variant may be a reference, which keeps a recursive structure from copying
its children:

```v
type Node = &Leaf | &Branch

struct Leaf {
    value int
}

struct Branch {
    left  int
    right int
}

fn main() {
    l := &Leaf{value: 1}
    n := Node(l)
    println(n is &Leaf)
    println(match n {
        &Leaf { n.value }
        &Branch { n.left + n.right }
    })
}
```
```output
true
1
```

## Common mistakes

| Mistake | What happens | Fix |
|---|---|---|
| Missing a variant in `match` | `` match must be exhaustive `` | Add the branch or `else` |
| `else` when all variants are covered | `` match expression is exhaustive, `else` is unnecessary `` | Remove the `else` |
| `s.radius` without narrowing | `` field `radius` does not exist ... in these sumtype `Shape` variants `` | Use a `Circle` branch or `if s is Circle` |
| `s as Circle` on a `Rectangle` | Runtime panic: `as cast: cannot cast ...` | Check with `is` first, or use `match` |
| Adding `none` as a variant | `` named sum type cannot have none as its variant `` | Use `?Shape` for an optional sum type |
| Expecting an interface's dynamic dispatch | A sum type is a closed set of concrete types | Use an interface for open polymorphism |

## Reference

| Form | Meaning |
|---|---|
| `type S = A ...` | Declare a sum type; variants are separated by `|` |
| `S(a)` | Convert a variant to the sum type |
| `match s { A { ... } B { ... } }` | Handle each variant, narrowed |
| `s is A` | Test the variant; narrows inside `if` |
| `s as A` | Convert to a variant; panics when wrong |

## Exercises

1. Define `type Expr = int | string`, then write `describe(e Expr) string` with a `match`.
2. Add a `Square` variant to `Shape` and a `perimeter()` method that handles every variant.
3. Call `as` on the wrong variant once, read the panic, then rewrite it with `is`.

## Next

[Pattern Matching](ch06-03-pattern-matching.md)
