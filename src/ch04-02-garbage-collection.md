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
[Memory Management](ch18-memory-management.md)).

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

## Next

[Autofree](ch04-03-autofree.md)
