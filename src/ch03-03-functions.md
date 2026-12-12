# Functions

A function is a named piece of work: give it a name, the values it needs
(parameters), and what it hands back (the return type). V has plain functions
and methods on types - this page covers plain functions; methods are in
[Structs](ch05-structs.md).

## Declaring and calling

```v
fn add(a int, b int) int {
    return a + b
}

fn main() {
    result := add(2, 3)
    println(result)
}
```
```output
5
```

Reading the signature from left to right: `fn`, the name, the parameters as
`name type` pairs, then the return type. `main` is special: it takes no
parameters and returns nothing.

## Parameters are immutable

Like every variable, a parameter is read-only unless declared otherwise:

```v ignore
fn inc(x int) {
    x++ // error: `x` is immutable
}
```

`mut` is only allowed for arrays, interfaces, maps, pointers and structs.
For a number, return the new value instead:

```v
fn inc(x int) int {
    return x + 1
}

fn main() {
    n := 41
    println(inc(n))
}
```
```output
42
```

When the argument is a struct or an array, `mut` lets the function change the
caller's value - that is covered in
[Ownership and Memory](ch04-ownership-and-memory.md).

## Returning values

A function can return nothing, one value, or several:

```v
fn greet(name string) {
    println('Hello, ${name}!')
}

fn divmod(a int, b int) (int, int) {
    return a / b, a % b
}

fn main() {
    greet('World')
    q, r := divmod(17, 5)
    println('quotient: ${q}, remainder: ${r}')
}
```
```output
Hello, World!
quotient: 3, remainder: 2
```

`(int, int)` is a tuple of return types. At the call site you can unpack all of
them, or drop one with `_`:

```v
fn divmod(a int, b int) (int, int) {
    return a / b, a % b
}

fn main() {
    q, _ := divmod(17, 5)
    println(q)
}
```
```output
3
```

`return` also stops the function early, which is often clearer than nesting:

```v
fn sign(n int) string {
    if n < 0 {
        return 'negative'
    }
    if n > 0 {
        return 'positive'
    }
    return 'zero'
}

fn main() {
    println(sign(-5))
    println(sign(0))
    println(sign(3))
}
```
```output
negative
zero
positive
```

## Variadic functions

A parameter written `...T` accepts any number of arguments of type `T`, bound
as an array:

```v
fn sum(nums ...int) int {
    mut total := 0
    for n in nums {
        total += n
    }
    return total
}

fn main() {
    println(sum(1, 2, 3))
    println(sum(10, 20))
}
```
```output
6
30
```

## Functions are hoisted

A function can be called before the line that declares it:

```v
fn main() {
    println(add(2, 3))
}

fn add(a int, b int) int {
    return a + b
}
```
```output
5
```

## Functions as values

A function's type is written `fn (int) int` - parameters in parentheses, then
the return type. That makes functions passable like any other value:

```v
fn apply(f fn (int) int, x int) int {
    return f(x)
}

fn double(x int) int {
    return x * 2
}

fn main() {
    println(apply(double, 21))
    square := fn (x int) int {
        return x * x
    }
    println(apply(square, 7))
}
```
```output
42
49
```

Anonymous functions written with `fn (...) { ... }` are covered in more depth
in [Functional Features](ch13-functional-features.md).

## Recursion

A function may call itself; the base case stops it:

```v
fn fact(n int) int {
    if n <= 1 {
        return 1
    }
    return n * fact(n - 1)
}

fn main() {
    println(fact(5))
}
```
```output
120
```

## Functions that can fail

A return type of `?T` means "a value or nothing", and `!T` means "a value or an
error". The caller must handle the failure before using the value:

```v ignore
fn parse_port(s string) !int {
    n := s.int()
    if n < 1 || n > 65535 {
        return error('not a port: ${s}')
    }
    return n
}
```

That is the subject of [Error Handling](ch09-error-handling.md).

## Going deeper

- Functions have no default parameter values and V has no overloading: each
  name is declared once.
- Everything declared inside a function is local to it; nothing leaks out
  except through the return value (or a `mut` argument).
- `@[inline]` asks the compiler to inline a small function - a hint for
  hot paths, covered in [Performance](ch22-performance-and-benchmarking.md).

## Common mistakes

| Mistake | What happens | Fix |
|---|---|---|
| `mut` on an `int` parameter | Compile error: mutable arguments are only allowed for arrays, interfaces, maps, pointers, structs or their aliases | Return the new value |
| Changing a parameter | Compile error: it is immutable | Declare it `mut` (structs/arrays) or return a value |
| Forgetting the return type | The function cannot return a value | Add `int`, `string`, ... after the parameters |
| Two functions with the same name | Compile error | Rename one |

## Exercises

1. Write `max(a int, b int) int` without using a built-in.
2. Write `count_vowels(s string) int`, then print it for `'naïve'`.
3. Write a recursive `fib(n int) int` and compare `fib(10)` with an iterative version.

## Next

[Comments](ch03-04-comments.md)
