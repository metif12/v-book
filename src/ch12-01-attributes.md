# Attributes

An attribute is a compiler instruction written in `@[...]` directly before a
declaration. It applies to that declaration only, and several can be combined
with `;`.

`@[deprecated]` marks an item as old. The compiler warns wherever it is still
used, and an argument adds the reason:

```v
@[deprecated]
fn old_add(a int, b int) int {
    return a + b
}

@[deprecated: 'Use old_multiply instead']
fn old_multiply(a int, b int) int {
    return a * b
}

fn main() {
    println(old_add(1, 2))
    println(old_multiply(3, 4))
}
```
```output
3
12
```

The warnings are compile-time messages on stderr - the program still runs.

`@[inline]` asks the C compiler to paste a small function into its call sites,
removing the call overhead at the cost of a larger binary:

```v
@[inline]
fn square(x int) int {
    return x * x
}

fn main() {
    println(square(5))
}
```
```output
25
```

`@[unsafe]` marks a function as one that does dangerous things. Callers are
warned unless they call it inside an `unsafe` block:

```v
@[unsafe]
fn read_pointer(ptr voidptr) int {
    return unsafe { *(&int(ptr)) }
}

fn main() {
    x := 42
    println(unsafe { read_pointer(&x) })
}
```
```output
42
```
## Attributes that depend on the build

`@[if condition]` compiles a declaration only when the condition holds, which is
how a debug-only helper exists in debug builds and vanishes in release builds:

```v
@[if debug]
fn log_debug(msg string) {
    println('debug: ${msg}')
}

fn main() {
    $if debug {
        log_debug('starting')
    }
    println('done')
}
```
```output
done
```

Only functions that return nothing can carry `@[if]`, because a caller cannot
use a value that may not exist.

