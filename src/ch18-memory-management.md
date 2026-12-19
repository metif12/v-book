# Chapter 18: Memory Management Deep Dive

Every value in a program lives somewhere: in a function's stack frame, or on
the heap where it can outlive the frame that created it. Who frees the heap
memory afterwards - a garbage collector, the compiler, or you - is the choice
this chapter is about. V's default answer works for almost every program; the
rest of this chapter is for the cases where you need another one.


## In this chapter

- [Stack, Heap and the Collector](ch18-01-stack-heap-and-the-collector.md)
- [Memory Strategies](ch18-02-memory-strategies.md)

## Going deeper

### VGC: V's own collector

V also ships its own collector, written in V: `-gc vgc`. It is a concurrent
tri-color mark-and-sweep collector with parallel marking and size-class
allocation, and because it is V code plus one small platform header, it also
works when cross-compiling. It is selected explicitly:

```v
fn main() {
    $if vgc ? {
        println('using VGC')
    } $else {
        println('using another mode')
    }
}
```
```output
using another mode
```

Boehm is still the default; `-gc vgc` is the opt-in. The available modes are
listed in the reference.

### Ownership checking: `-ownership`

V has an optional ownership system, inspired by Rust, that catches use-after-move
at compile time. It is off by default and is enabled with `-ownership`. It tracks
owned values - strings created with `.to_owned()` or `.clone()`, and aggregates
that contain owning fields - and rejects using one after it has been moved:

```v ignore
fn main() {
    s1 := 'hello'.to_owned()
    s2 := s1          // s1 is moved into s2
    println(s1)       // error: use of moved value: `s1`
}
```

Assigning an owned value moves it; passing it to a function by value moves it
too. `.clone()` makes an independent copy instead, and `&` borrows without
moving:

```v
fn length(s &string) int {
    return s.len
}

fn main() {
    s := 'hello'
    n := length(&s)
    println(n)
    println(s)
}
```
```output
5
hello
```

Ownership mode defines an `ownership` compile-time flag, so code can adapt:

```v
fn main() {
    $if ownership ? {
        println('ownership checking on')
    } $else {
        println('ownership checking off')
    }
}
```
```output
ownership checking off
```

It is a checker, not a replacement for the collector: a program can be built
with `-ownership` and any GC mode. Run it on a program that already works, and
fix what it reports - or leave it off, which is what most programs do.

### Struct layout: `sizeof`, packing and heap placement

`sizeof` and `__offsetof` expose what the compiler decided about a type:

```v
struct Mixed {
    a u8
    b int
    c f64
}

fn main() {
    println(sizeof(int))
    println(sizeof(u8))
    println(sizeof(bool))
    println(sizeof(f64))
    println(sizeof(string))
    println(sizeof([]int))
    println(sizeof(Mixed))
    println(__offsetof(Mixed, a))
    println(__offsetof(Mixed, b))
    println(__offsetof(Mixed, c))
}
```
```output
8
1
1
8
24
48
24
0
8
16
```

These numbers are for a 64-bit build. A struct is padded so each field starts
at an aligned offset - that is why `Mixed` is bigger than the sum of its fields.
`@[packed]` removes the padding when size matters more than speed:

```v
@[packed]
struct Packed {
    a u8
    b int
}

struct Normal {
    a u8
    b int
}

fn main() {
    println(sizeof(Packed))
    println(sizeof(Normal))
}
```
```output
9
16
```

`@[heap]` is the other direction: it tells the compiler to always allocate a
struct on the heap, which matters when a reference to it must outlive the
function that created it:

```v
@[heap]
struct Node {
mut:
    value int
}

fn make_node(value int) &Node {
    return &Node{value: value}
}

fn main() {
    node := make_node(7)
    println(node.value)
}
```
```output
7
```

### Struct of arrays: `@[soa]`

For data that is scanned field by field - particles, entities, columns of a
table - an array of structs wastes cache: every element drags all its fields
along. `@[soa]` makes the C backend generate a companion struct-of-arrays type
for a struct: one array per field, plus `len` and `cap`, with
`_new`, `_push`, `_get`, `_free` and related helpers. The companion is a C-level
type, so you reach it through C interop:

```v
@[soa]
struct Particle {
    id   int
    name string
}

@[typedef]
struct C.Particle_SOA {
    len  int
    cap  int
    id   &int
    name &string
}

fn C.Particle_SOA_new(int, int) C.Particle_SOA
fn C.Particle_SOA_push(&C.Particle_SOA, Particle)
fn C.Particle_SOA_get(C.Particle_SOA, int) Particle
fn C.Particle_SOA_free(&C.Particle_SOA)

fn main() {
    mut soa := C.Particle_SOA_new(0, 2)
    for i in 0 .. 5 {
        C.Particle_SOA_push(&soa, Particle{id: i * 10, name: 'p' + i.str()})
    }
    last := C.Particle_SOA_get(soa, 4)
    println('${soa.len}:${soa.cap}:${last.id}:${last.name}')
    C.Particle_SOA_free(&soa)
    println('${soa.len}:${soa.cap}')
}
```
```output
5:8:40:p4
0:0
```

Walking every `id` touches only the `id` array - that is the point of the
layout.

## Common mistakes

| Mistake | What happens | Fix |
|---|---|---|
| Using `byte` | `byte(65)` is `unknown function: byte` | Use `u8`; `sizeof(u8) == 1` |
| `-gc none` in a long-running program | Memory grows without bound | Keep the collector, use `-autofree`, or free manually |
| `-prealloc` in a server | Arenas are freed in bulk, not per request | Use the collector or `arena` scoped arenas |
| Passing an owned string twice with `-ownership` | Compile error: use of moved value | `.clone()` it or pass `&s` |
| Using a value after `free()` | Undefined behaviour - the memory may be reused | Free only what you no longer use |
| Expecting `[]int` assignment to copy | Both names share the buffer | Call `.clone()` |
| Printing an address as if it were stable | It changes between runs and builds | Never compare printed addresses |

## Reference

### Collector and memory flags

| Flag | Effect |
|---|---|
| (default) / `-gc boehm` | Boehm conservative collector |
| `-gc boehm_full`, `-gc boehm_incr` | Full / incremental-generational collection |
| `-gc boehm_full_opt`, `-gc boehm_incr_opt` | Optimized variants of the two |
| `-gc boehm_leak` | Leak-detection mode for `gc_check_leaks()` |
| `-gc none` | No collector; free manually or let the OS clean up |
| `-gc vgc` | V's own concurrent mark-and-sweep collector |
| `-autofree` | Insert frees where values die |
| `-manualfree` | Do not insert them |
| `-prealloc` | Arena allocation for short-lived batch programs |
| `-ownership` | Compile-time move/borrow checking |
| `-race` | Race detector; uses no GC and no `-prealloc` |

### Allocation attributes

| Attribute | Effect |
|---|---|
| `@[heap]` | Always allocate the struct on the heap |
| `@[packed]` | Remove padding between fields |
| `@[soa]` | Generate a struct-of-arrays companion type |

### Runtime functions

| Function | Meaning |
|---|---|
| `gc_collect()` | Run a collection now (if there is a collector) |
| `gc_heap_usage()` | `GCHeapUsage{heap_size, free_bytes, total_bytes, unmapped_bytes, bytes_since_gc}` |
| `gc_memory_use()` | Bytes of allocated blocks currently in use |
| `gc_check_leaks()` | Report leaks under `-gc boehm_leak`; no-op otherwise |
| `free(ptr)` | Free a pointer (in `unsafe`) |
| `container.free()` | Free an array, map or string (in `unsafe`) |

### Compile-time conditions

| Condition | True when |
|---|---|
| `prealloc` | Built with `-prealloc` |
| `autofree` | Built with `-autofree` |
| `ownership ?` | Built with `-ownership` |
| `gcboehm` | Using Boehm |
| `vgc ?` | Using VGC |

## Exercises

1. Run the heap-usage example with the default GC and with `-gc none`, and explain each boolean.
2. Write a struct with a string field, pass it by value to a function twice under `-ownership`, read the error, then fix it with a `&` parameter.
3. Add `@[packed]` to a struct holding a `u8` and an `int`, and compare `sizeof` with and without it.

## Next

[Chapter 19: Tooling](ch19-tooling.md)
