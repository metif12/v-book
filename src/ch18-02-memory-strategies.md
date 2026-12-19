# Memory Strategies

`-gc none` disables the collector entirely. Memory stays allocated until you
free it or the process exits:

```v
fn main() {
    mut data := []int{len: 1000, init: 0}
    for i in 0 .. 1000 {
        data[i] = i * 2
    }
    println(data[500])
    unsafe {
        data.free()
    }
}
```
```output
1000
```

For a short-lived tool - a compiler, a converter, a script - this is often a
win: no tracing, no pauses, and the operating system reclaims everything at
exit. For a long-running program it is a leak unless you free carefully.

`free()` works on pointers and on the built-in containers. It belongs in an
`unsafe` block - the compiler warns when it is called outside one:

```bash
v -gc none main.v
```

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

## Arena allocation: `-prealloc`

`-prealloc` allocates from large arenas and frees them in bulk. It is aimed at
short-lived, single-threaded, batch-style programs - the same niche as
`-gc none`, without the manual frees:

```v
fn main() {
    $if prealloc {
        println('arena allocation')
    } $else {
        println('default allocation')
    }
}
```
```output
default allocation
```

`v -prealloc run main.v` prints `arena allocation`. The `$if prealloc`
condition lets library code adapt to the mode.

For scoped arenas inside a program, import the `arena` module. While an arena is
pushed on a thread, that thread's allocations come from it and are released
together:

```v
import arena

fn main() {
    mut a := arena.new()
    mut results := []string{}
    for i in 0 .. 3 {
        a.push()
        s := 'iteration ${i}: ' + 'x'.repeat(i)
        a.pop()
        results << s.clone()
        a.reset()
    }
    a.free()
    println(results)
}
```
```output
['iteration 0: ', 'iteration 1: x', 'iteration 2: xx']
```

The `clone()` copies each result out of the arena before `reset()` reuses its
memory. Arenas keep memory bounded in long-running programs built with
`-gc none`.
