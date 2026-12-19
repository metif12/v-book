# Methods

A method is a function with a receiver: the value it is called on. The
receiver is written in parentheses before the name:

```v
struct Point {
    x int
    y int
}

fn (p Point) str() string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := Point{x: 10, y: 20}
    println(p.str())
    println(p)
    println('p = ${p}')
}
```
```output
(10, 20)
(10, 20)
p = (10, 20)
```

`str()` is special: `println` and string interpolation call it when a type
defines it, which is why the struct prints as `(10, 20)` instead of its raw
fields.

## Value receivers work on a copy

A receiver without `mut` is a copy of the value. The method can read it, and
changing it would only change the copy:

```v
struct Counter {
mut:
    n int
}

fn (c Counter) peek() int {
    return c.n
}

fn (mut c Counter) inc() {
    c.n++
}

fn main() {
    mut c := Counter{n: 1}
    c.inc()
    println(c.peek())
    println(c.n)
}
```
```output
2
2
```

`inc` has a `mut` receiver: it changes the original, and the variable must be
declared `mut` at the call site. `peek` cannot change anything.

## Pointer receivers

`&T` as a receiver passes the address instead of the value - useful for big
structs you only want to read:

```v
struct Point {
    x int
    y int
}

fn (p &Point) shifted(dx int) Point {
    return Point{x: p.x + dx, y: p.y}
}

fn main() {
    p := Point{x: 10, y: 20}
    println(p.shifted(5))
}
```
```output
Point{
    x: 15
    y: 20
}
```

## Methods on aliases

A type alias can have methods too, which is how you add behaviour to a
primitive:

```v
type Celsius = f64

fn (c Celsius) fahrenheit() f64 {
    return f64(c) * 9.0 / 5.0 + 32.0
}

fn main() {
    println(Celsius(100).fahrenheit())
}
```
```output
212.0
```

The cast `f64(c)` is needed: an alias is a distinct type, and V converts
explicitly.

## Chaining

A method that returns a value can be chained:

```v
struct Vec {
    x int
    y int
}

fn (v Vec) add(o Vec) Vec {
    return Vec{x: v.x + o.x, y: v.y + o.y}
}

fn main() {
    a := Vec{x: 1, y: 2}
    b := Vec{x: 3, y: 4}
    println(a.add(b).add(a))
}
```
```output
Vec{
    x: 5
    y: 8
}
```

## Static methods

A method defined on the type itself, with no receiver, is a static method - a namespaced function rather than a constructor in the class sense:

```v
struct User {
	name string
}

fn User.new(name string) User {
	return User{name: name}
}

fn main() {
	user := User.new('Ada')
	println(user.name)
}
```

Call it as `User.new(...)`. It may share its name with an instance method (`User.draw()` and `user.draw()` resolve separately), and grouping a type's helpers under its name keeps callers organized.

## Going deeper

- Methods live in the type's namespace: `Point.str` and `Vec.str` do not
  clash, but you cannot overload one name on the same type with different
  parameter types.
- A `mut` receiver is passed by reference - the same rule as `mut` function
  arguments ([Functions](ch03-03-functions.md)).
- Interface method sets are made of methods, so a type "implements" an
  interface by having the right methods (see
  [Advanced Features](ch17-advanced-features.md)).

## Common mistakes

| Mistake | What happens | Fix |
|---|---|---|
| Calling a `mut` method on a non-`mut` value | Compile error | Declare the variable `mut` |
| Expecting a value receiver to mutate | It changes a copy | Use a `mut` receiver |
| `fn str() string` without a receiver | It is a plain function, not a method | Add `(p Point)` |
| Forgetting the receiver type | Compile error | Write the receiver explicitly |

## Exercises

1. Give a `Rectangle` struct `area()` and `scale(factor int)` methods.
2. Define `str()` on a `Money` struct so it prints as `12.50 USD`.
3. Add a `Celsius` alias and both `fahrenheit()` and `kelvin()` methods.

## Next

[Embedded Structs](ch05-03-embedded-structs.md)
