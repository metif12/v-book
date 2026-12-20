# References

A reference - written `&T` - is a value that points at another value. It has
two everyday uses: avoid copying large data, and let a function change its
caller's value.

## Addresses and dereferencing

`&x` is the address of `x`; `*p` reads the value at address `p`:

```v
struct Point {
    x int
    y int
}

fn main() {
    x := 42
    p := &x
    println(*p)      // * reads through the pointer
    pt := Point{x: 1, y: 2}
    q := &pt
    println(q.x)     // fields are dereferenced automatically
    println((*q).y)  // the explicit form
}
```
```output
42
1
2
```

`p` is a `&int` and `q` is a `&Point`. The type says what is on the other side.

## References as parameters

A pointer parameter avoids copying a big struct. To change the value behind it,
both the parameter and the argument must be marked `mut`:

```v
struct Counter {
mut:
    n int
}

fn bump(mut c &Counter) {
    c.n++
}

fn main() {
    mut c := Counter{}
    bump(mut &c)
    println(c.n)
}
```
```output
1
```

The usual form is the same idea without writing `&` at the call site: a `mut`
struct parameter is passed by reference anyway:

```v
struct Counter {
mut:
    n int
}

fn bump(mut c Counter) {
    c.n++
}

fn main() {
    mut c := Counter{}
    bump(mut c)
    println(c.n)
}
```
```output
1
```

`mut` is only allowed for arrays, interfaces, maps, pointers, structs and
their aliases. A number cannot be passed mutably - return the new value:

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

## Arrays are already reference-like

An array variable holds a header pointing at its buffer, so a function with a
`mut` array parameter changes the caller's elements:

```v
fn modify(mut arr []int) {
    arr << 42
}

fn main() {
    mut data := [1, 2, 3]
    modify(mut data)
    println(data)
}
```
```output
[1, 2, 3, 42]
```

## Methods with pointer receivers

Methods are functions with a receiver; `mut` on the receiver works the same
way (see [Structs](ch05-structs.md)):

```v
struct Counter {
mut:
    n int
}

fn (mut c Counter) inc() {
    c.n++
}

fn main() {
    mut c := Counter{}
    c.inc()
    println(c.n)
}
```
```output
1
```

## Lifetimes: a reference must not outlive its value

A reference is only valid while the value it points at is alive. Returning the
address of a local variable is a bug - the frame is gone when the caller reads it:

```v ignore
fn bad() &int {
    x := 42
    return &x // the frame dies: this address is stale
}
```

V does not have Rust-style lifetime annotations; it checks what it can at
compile time, and the rest is your responsibility.

## Going deeper

- The address of a local is a stack address. `&x` is allowed in safe code, but
  storing it beyond the variable's life is not safe.
- Pointer arithmetic (`p + 1`) is only available inside `unsafe` - see
  [Chapter 12: Advanced Features](ch12-advanced-features.md).
- C interop passes raw pointers (`voidptr`) across the boundary; the rules for
  keeping them alive are in [C Interop](ch15-c-interop.md).

## Common mistakes

| Mistake | What happens | Fix |
|---|---|---|
| `fn f(mut x int)` | Compile error: mutable arguments are only allowed for arrays, interfaces, maps, pointers, structs or their aliases | Return the new value |
| `bump(c)` for `fn bump(mut c Counter)` | Compile error: the argument is not mutable | Call `bump(mut c)` |
| Reading through a stale pointer | Undefined behaviour | Keep the owner alive |
| Expecting `&` to copy | It points; it does not clone | Use `.clone()` for a copy |

## Reference

| Form | Meaning |
|---|---|
| `&x` | Address of `x` |
| `p := &T{}` | Pointer to a new struct value |
| `*p` | The value `p` points at |
| `p.field` | Field access through a pointer (auto-dereference) |
| `fn f(x &T)` | Read through a pointer |
| `fn f(mut x &T)` + `f(mut &x)` | Change through a pointer |
| `fn f(mut x T)` + `f(mut x)` | The usual way to change a struct argument |

## Exercises

1. Write `fn swap(mut a int, mut b int)` - then explain why it does not compile, and write `swap(a int, b int) (int, int)` instead.
2. Make a `Counter` struct with `inc()` and `reset()` methods and call both.
3. Predict what `println(*q)` prints for a `&Point` - then check.

## Next

[Memory Internals](ch04-05-memory-internals.md)
