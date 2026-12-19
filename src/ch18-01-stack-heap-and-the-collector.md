# Stack, Heap and the Collector

Local scalars and small structs live on the stack. They are cheap: allocating
one is moving the stack pointer, and freeing one happens automatically when the
function returns.

Heap memory is different. It is allocated on demand, shared through pointers,
and freed separately. Strings, arrays and maps are heap-backed, and a struct
whose address escapes a function is promoted to the heap by the compiler.

This is why copying behaves differently for the two groups:

```v
struct Point {
mut:
    x int
    y int
}

fn main() {
    a := Point{x: 1, y: 2}
    mut b := a
    b.x = 99
    println('a.x = ${a.x}, b.x = ${b.x}')

    mut xs := [1, 2, 3]
    mut ys := xs
    ys[0] = 99
    println(xs)
    println(ys)
}
```
```output
a.x = 1, b.x = 99
[99, 2, 3]
[99, 2, 3]
```

A struct is a value: `b := a` copies it, so `a` is untouched. An array variable
is a small header pointing at a shared buffer: `ys := xs` copies the header, so
both names see the same elements. Use `.clone()` when you want an independent
array.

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
