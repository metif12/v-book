# Chapter 10: Generics

Generics let you write code that works with any type. A type parameter - the
`T` in `[T]` - stands for a concrete type chosen by the caller, so one `Stack`
definition serves `Stack[int]`, `Stack[string]` and every other element type
without giving up static typing.

V resolves generics at compile time. For each type you use, the compiler
produces a concrete version of the code - the C output of a program that calls
`max[int]` and `max[f64]` contains two separate functions, one per type.

## The basics

A generic function declares its type parameters in square brackets:

```v
fn max[T](a T, b T) T {
    return if a > b { a } else { b }
}

fn main() {
    println(max(3, 7))
    println(max(3.14, 2.71))
    println(max('apple', 'pear'))
    println(max[int](3, 7))
}
```
```output
7
3.14
pear
7
```

`T` is inferred from the arguments, so `max(3, 7)` is `max[int]`. You can also
name the type explicitly: `max[int](3, 7)`.

## Generic structs

A struct can carry type parameters too, and methods repeat them:

```v
struct Stack[T] {
mut:
    items []T
}

fn (mut s Stack[T]) push(item T) {
    s.items << item
}

fn (mut s Stack[T]) pop() ?T {
    if s.items.len == 0 {
        return none
    }
    return s.items.pop()
}

fn main() {
    mut s := Stack[int]{}
    s.push(1)
    s.push(2)
    println(s.pop() or { -1 })
    println(s.pop() or { -1 })
    println(s.pop() or { -1 })
}
```
```output
2
1
-1
```

The element type must be written at the construction site: `Stack{}` cannot
infer `T` from nothing.

A struct can have several parameters, and a method sees all of them:

```v
struct Pair[A, B] {
    first  A
    second B
}

fn (p Pair[A, B]) describe() string {
    return '${p.first} and ${p.second}'
}

fn main() {
    p := Pair[int, string]{first: 1, second: 'one'}
    println(p.describe())
}
```
```output
1 and one
```

## What a type parameter can do

V has no constraint syntax: `fn sum[T: int]` is a syntax error. Instead, `T`
can do whatever the types you instantiate it with support:

- Operators: `>` works for `int`, `f64` and `string`, so `max[T]` works for
  them. A struct without `>` fails at instantiation.
- Methods: a generic function may call a method on `T` if every type it is
  called with has it:

```v
struct User {
    name string
}

fn (u User) hello() string {
    return 'hi ${u.name}'
}

fn greet[T](x T) string {
    return x.hello()
}

fn main() {
    println(greet(User{name: 'V'}))
}
```
```output
hi V
```

- Conversions and reflection: `T(0)` converts a literal (for numeric types),
  and `T.name` is the type's name at compile time:

```v
fn sum[T](items []T) T {
    mut total := T(0)
    for item in items {
        total += item
    }
    return total
}

fn describe[T](x T) string {
    return '${T.name}: ${x}'
}

fn main() {
    println(sum([1, 2, 3]))
    println(sum([1.0, 2.0, 3.0]))
    println(describe(1))
    println(describe('hi'))
}
```
```output
6
6.0
int: 1
string: hi
```

- Compile-time branches: `$if T is int` is resolved per instantiation:

```v
fn kind[T](x T) string {
    $if T is int {
        return 'int ${x}'
    } $else $if T is string {
        return 'string ${x}'
    } $else {
        return 'other'
    }
}

fn main() {
    println(kind(1))
    println(kind('hi'))
    println(kind(1.5))
}
```
```output
int 1
string hi
other
```

## Going deeper

**Inference works from arguments, not from the left side.** `Stack{}` fails
with "could not infer generic type `T` in generic struct `Stack[T]`"; write
`Stack[int]{}`.

**Generic functions compose.** A function can take another function, and the
type parameters flow through:

```v
fn map_items[T, U](items []T, f fn (T) U) []U {
    mut out := []U{cap: items.len}
    for item in items {
        out << f(item)
    }
    return out
}

fn main() {
    println(map_items([1, 2, 3], fn (x int) string { return 'n${x}' }))
}
```
```output
['n1', 'n2', 'n3']
```

**Generic map helpers need two parameters.** The key and the value type are
independent:

```v
fn get_or[K, V](m map[K]V, key K, fallback V) V {
    return m[key] or { fallback }
}

fn main() {
    m := {
        'a': 1
        'b': 2
    }
    println(get_or(m, 'a', 0))
    println(get_or(m, 'z', 0))
}
```
```output
1
0
```

**Methods can add their own parameter.** The receiver's `T` and the method's
`U` are separate:

```v
struct Stack[T] {
mut:
    items []T
}

fn (mut s Stack[T]) push(item T) {
    s.items << item
}

fn (mut s Stack[T]) map[U](f fn (T) U) []U {
    mut out := []U{}
    for item in s.items {
        out << f(item)
    }
    return out
}

fn main() {
    mut s := Stack[int]{}
    s.push(2)
    s.push(3)
    println(s.map(fn (x int) string { return x.str() }))
}
```
```output
['2', '3']
```

**Generic structs can hold options**, which is how a container expresses an
empty slot:

```v
struct Box[T] {
    value ?T
}

fn main() {
    b := Box[int]{}
    println(b.value or { -1 })
    c := Box[int]{value: 5}
    println(c.value or { -1 })
}
```
```output
-1
5
```

**Other generic forms exist**: interfaces (`interface Speaker[T]`), sum type
aliases (`type Value[T] = Foo | Bar`), and plain aliases (`type List[T] = []T`):

```v
type List[T] = []T

fn main() {
    x := List[int]([7, 8])
    println(x[0])
}
```
```output
7
```

**Reflection over a generic struct** is available at compile time:

```v
struct User {
    name string
    age  int
}

fn fields[T](x T) {
    $for field in T.fields {
        println(field.name)
    }
}

fn main() {
    fields(User{name: 'V', age: 3})
}
```
```output
name
age
```

## Common mistakes

| Mistake | What happens | Fix |
|---|---|---|
| `Stack{}` | Compile error: could not infer generic type `T` | `Stack[int]{}` |
| `fn f[T: int]` | Syntax error: unexpected token `:` | V has no constraints; use the operations you need |
| `a > b` on a struct `T` | Compile error at instantiation | Give the type the operation, or use another type |
| Calling `x.hello()` on a `T` without `hello()` | Compile error at instantiation | Only pass types that implement it |
| Forgetting the type at a struct literal | Inference error | Write `Stack[int]{}` |

## Reference

| Form | Meaning |
|---|---|
| `fn f[T](x T) T` | A generic function |
| `f[int](x)` | Explicit instantiation |
| `struct S[T] { }` | A generic struct |
| `S[int]{}` | Instantiate it |
| `fn (s S[T]) m() T` | A method on a generic struct |
| `fn (s S[T]) m[U](...)` | A method with its own parameter |
| `interface I[T] { }` | A generic interface |
| `type L[T] = []T` | A generic alias |
| `T(0)`, `sizeof(T)`, `T.name` | Operations inside generic code |
| `$if T is int { }` | Compile-time type branch |
| `$for field in T.fields { }` | Compile-time field reflection |

## Exercises

1. Write `min[T]` and call it with `int`, `f64` and `string` values.
2. Write a generic `Queue[T]` with `push` and `pop() ?T`, and drain it until it
   returns `none`.
3. Write `contains[T](items []T, x T) bool` using `==`. Which types can it be
   called with, and why?
