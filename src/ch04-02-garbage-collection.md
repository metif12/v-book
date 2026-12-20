# Garbage Collection

Every heap allocation needs someone to free it. V's default answer is a garbage
collector: it finds memory nothing points to any more and reclaims it. Most
programs keep that default and never think about it.

## The default collector

V uses the Boehm-Demers-Weiser conservative garbage collector unless you ask
for another mode. "Conservative" means it treats anything that looks like a
pointer as one: it may keep an object alive a little longer than necessary, but
it never frees one that is still reachable.

```v
fn main() {
    mut names := []string{}
    for i in 0 .. 100 {
        names << 'name ${i}'
    }
    println(names.len)
}
```
```output
100
```

You never call `free()` for this. The trade-off is a little CPU for tracing,
and memory that may be returned later than you would like.

## Choosing a mode

| Mode | Flag | Who frees | Best for |
|---|---|---|---|
| Boehm GC (default) | `-gc boehm` or nothing | The collector | Ordinary programs, servers, anything long-running |
| No collector | `-gc none` | You, or the OS at exit | Short-lived tools, compilers, batch jobs |
| Arena | `-prealloc` | Everything at once, at exit | One-shot, single-threaded batch work |
| Autofree | `-autofree` | The compiler inserts frees | Programs that must not run a collector |

## -gc none

```bash
v -gc none main.v
```

Nothing is collected. Memory stays until you free it or the process exits. For
a tool that runs once and exits - a compiler, a converter, a script - that is
often a big win: no tracing, no pauses, and the operating system reclaims
everything at exit.

What you give up: a reference cycle leaks, and a long-running program grows
without bound unless it frees manually with `unsafe { ptr.free() }` (see
[Memory Management](ch04-ownership-and-memory.md)).

## -prealloc

```bash
v -prealloc main.v
```

Allocations come from big arenas, and everything is freed when the process
exits. It suits short-lived, single-threaded, batch-style programs - not
servers.

## -autofree

The compiler inserts frees where a value stops being used. It is stricter than
the collector: sharing a value in a way the compiler cannot follow is rejected
rather than leaked. [Autofree](ch04-03-autofree.md) covers it.

## New in 0.5.x

V 0.5.2 added two memory features worth knowing about:

- **VGC** - a concurrent tri-color mark-and-sweep collector written in V
  (translated from Go), alongside the classic modes above.
- **`-ownership`** - an optional compile-time checker that rejects using a
  value after it has been moved:

```bash
v -ownership file.v
```

```v ignore
fn main() {
    s1 := 'hello'.to_owned()
    s2 := s1          // s1 is moved into s2
    println(s1)       // error: use of moved value: `s1`
}
```

## Race builds

`-race` needs the default collector: `-gc none` and `-prealloc` hide
allocations from ThreadSanitizer. A program you want to race-test is a program
you run under the GC.

## Going deeper

- Boehm stops the world while it traces. A latency-sensitive hot loop should
  allocate little, or the pauses will show up in the tail.
- Memory is not returned to the operating system promptly, so a process's RSS
  can stay high after a spike. That is normal for collectors.
- `v -stats run main.v` reports allocations - measure before changing modes.

## Reference

| Flag | Effect |
|---|---|
| (default) / `-gc boehm` | Boehm tracing collector |
| `-gc none` | No collector; manual or OS cleanup |
| `-prealloc` | Arena allocation, freed at exit |
| `-autofree` | Compiler-inserted frees |
| `-ownership` | Compile-time move checking (not a collector) |
| `-race` | Race detector; requires the default collector |

## Exercises

1. Build the same program with the default GC and with `-gc none`, and compare `v -stats run` output.
2. Explain why a server should not be built with `-prealloc`.
3. Why does `-race` refuse to work with `-gc none`?

## The default garbage collector

By default V ships a garbage collector: heap memory that nothing points to any
more is reclaimed for you. You allocate normally and never call `free`:

```v
fn main() {
    mut names := []string{}
    for i in 0 .. 100 {
        names << 'name ${i}'
    }
    println(names.len)
}
```
```output
100
```

The default collector is the Boehm-Demers-Weiser collector (`-gc boehm`). It
traces what the program can still reach and reclaims the rest: memory that
nothing points to is freed, and memory that is still reachable is kept, even
if it is kept a little longer than strictly necessary.

You can ask the collector what it is doing. `gc_heap_usage()` returns a
`GCHeapUsage` struct and `gc_memory_use()` returns the bytes in use:

```v
fn main() {
    mut data := []int{len: 1000, init: 1}
    data << 2
    usage := gc_heap_usage()
    println(usage.heap_size > 0)
    println(usage.total_bytes > 0)
    println(gc_memory_use() > 0)
    gc_collect()
    println(data.len)
}
```
```output
true
true
true
1001
```

The same program compiled with `-gc none` prints `false` three times: without a
collector there is nothing to report.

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

## Next

[Autofree](ch04-03-autofree.md)
