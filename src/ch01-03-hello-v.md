# Hello, V!

A slightly more interesting program:

```v
fn main() {
    name := 'V'
    println('Hello, ${name}!')
    println('${name} is a great language.')
}
```
```output
Hello, V!
V is a great language.
```

Save it as `hello.v` and run it:

```bash
v run hello.v
```

```text
Hello, V!
V is a great language.
```

## String interpolation

`${expr}` inside a single-quoted string evaluates the expression and converts
its result to text:

```v
fn main() {
    a := 42
    b := 3.14
    println('a = ${a}, b = ${b}')
    println('a + 10 = ${a + 10}')
}
```
```output
a = 42, b = 3.14
a + 10 = 52
```

Any expression works, not just a name: arithmetic, function calls, field
access.

For a plain variable the braces can be left out:

```v
fn main() {
    name := 'V'
    println('Hello, $name!')
    println('Hello, ${name.to_upper()}!')
}
```
```output
Hello, $name!
Hello, V!
```

`$name` is shorthand for `${name}`; anything more complex needs the braces.

## Interpolation converts; `+` does not

`+` requires both sides to be the same type, so a number cannot be glued to a
string:

```v ignore
fn main() {
    n := 1
    println('n = ' + n) // does not compile: string + int
}
```

Interpolation is the fix - it converts anything:

```v
fn main() {
    n := 1
    println('n = ${n}')
}
```
```output
n = 1
```

## Variables

`:=` declares a variable and initializes it. The type is inferred:

```v
fn main() {
    name := 'V'
    version := 0.5
    is_awesome := true
    println('${name} v${version} is awesome: ${is_awesome}')
}
```
```output
V v0.5 is awesome: true
```

Variables are immutable by default - see
[Variables and Mutability](ch03-01-variables.md) for `mut`.

## Interpolation calls `str()`

For a struct, `${value}` uses its `str()` method when it has one:

```v
struct Point {
    x int
    y int
}

fn (p Point) str() string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := Point{x: 1, y: 2}
    println('point: ${p}')
}
```
```output
point: (1, 2)
```

That is how custom types print themselves nicely - see
[Methods](ch05-02-methods.md).

## Next

[Chapter 2: Building a Project](ch02-building-a-project.md)
