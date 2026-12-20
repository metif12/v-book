# Autofree

Autofree is a mode where the compiler inserts `free` calls for you, tracking
each value's lifetime at compile time instead of running a garbage collector.

```bash
v -autofree main.v
```

## How it thinks

Every heap value has an owner. When the owner goes out of scope, the compiler
places a free at the end of that scope. Returning a value moves ownership to
the caller; storing it in a struct moves it there.

```v
fn build(n int) []int {
    mut data := []int{}
    for i in 0 .. n {
        data << i
    }
    return data // ownership moves to the caller
}

fn main() {
    result := build(4)
    println(result)
}
```
```output
[0, 1, 2, 3]
```

## What it costs you

The compiler can only free what it can follow. Code that shares a value in a
way the analysis cannot prove safe is rejected rather than leaked, and the
rules are stricter than those of a tracing collector. That is why autofree is a
choice for constrained environments, not the default.

## When to use it

- You must not ship a collector (embedded targets, WASM, realtime-ish code).
- You want memory released deterministically at the end of a scope.
- Not for ordinary programs - the collector is more forgiving
  ([Garbage Collection](ch04-02-garbage-collection.md)).

## Compared with the collector

| | GC (default) | Autofree |
|---|---|---|
| Who frees | The collector at run time | The compiler, statically |
| Follows shared data | Yes | Only what it can prove |
| Pauses | Tracing pauses | None |
| Restrictions on your code | None | Stricter rules |

## Reference

| Flag | Effect |
|---|---|
| `-autofree` | Insert frees at scope end instead of collecting |

## Exercises

1. Build the example with and without `-autofree` and observe that both print the same result.
2. Explain why autofree cannot follow an array stored in two places.

## Autofree

`-autofree` has the compiler insert `free` calls where a value's lifetime
ends, so fewer objects ever reach the collector:

```v
fn build(n int) []int {
    mut data := []int{}
    for i in 0 .. n {
        data << i
    }
    return data
}

fn main() {
    result := build(4)
    println(result)
}

// v -autofree main.v
```
```output
[0, 1, 2, 3]
```

The compiler frees what it can prove is dead and leaves the rest to the GC, so
autofree is not a switch that removes the collector - it is a complement. It is
still marked work-in-progress; the default collector remains the safe choice.
`-manualfree` turns the inserted frees off, per build or per function with
`@[manualfree]`.

## Next

[References](ch04-04-references.md)
