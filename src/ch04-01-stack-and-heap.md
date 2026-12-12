# Stack and Heap

Every value a program creates lives somewhere in memory. V uses two regions
for that, and the difference explains most of what "memory management" means:
the **stack** is fast, small and automatic; the **heap** is large, flexible and
needs a policy for freeing.

## The stack

Each function call gets a frame on the stack holding its local variables and
return address. The stack grows and shrinks as calls happen, and a frame is
freed the instant its function returns - no bookkeeping, no collector.

What lives there: values whose size is known at compile time - numbers,
booleans, runes, struct values, fixed-size arrays, pointers.

```v
struct Point {
    x int
    y int
}

fn main() {
    n := 42
    p := Point{x: 1, y: 2}
    println('${n} ${p}')
}
```
```output
42 Point{
    x: 1
    y: 2
}
```

## The heap

The heap is for things whose size or lifetime is not known when the function is
compiled: an array that grows, a string built at run time, data returned from a
function and used after its frame is gone.

```v
fn main() {
    mut big := []int{}
    for i in 0 .. 1000 {
        big << i
    }
    println(big.len)
}
```
```output
1000
```

Allocation on the heap is slower than a stack bump, and - this is the important
part - something has to decide when the memory is freed again. That is the job
of the [garbage collector](ch04-02-garbage-collection.md), of
[autofree](ch04-03-autofree.md), or of you.

## A variable is not the data

For dynamic types the variable holds a small header - pointer, length,
capacity - while the elements live in a heap buffer. Copying the variable
copies the header, not the buffer:

```v
fn main() {
    mut a := [1, 2, 3]
    mut b := a
    b[0] = 99
    println(a)
}
```
```output
[99, 2, 3]
```

Both names see `[99, 2, 3]`. [References](ch04-04-references.md) goes deeper
into what is shared and what is copied.

## Escaping values

A value that must outlive its function cannot stay on that function's stack
frame, so V puts it on the heap:

```v
fn make() []int {
    mut v := []int{}
    v << 1
    v << 2
    return v
}

fn main() {
    println(make())
}
```
```output
[1, 2]
```

## You do not place values yourself

There is no `new` or `malloc` in normal V code. The compiler decides where a
value goes; you choose the memory *policy* (GC mode) and, when you need it,
you ask for an address with `&`.

## Going deeper

- The stack is small (a few megabytes at most) and the heap is limited by the
  machine. Deep recursion grows the stack; big data belongs on the heap.
- `unsafe { &x }` hands you the address of a stack value. That address is valid
  only while the frame lives - never return it.
- `v -stats run main.v` reports allocations, which is the honest way to see
  whether a hot path is heap-heavy before optimising it.

## Reference

| | Stack | Heap |
|---|---|---|
| Size | Small, fixed per frame | Large, grows on demand |
| Speed | Very fast | Slower |
| Freed | Automatically on return | By GC mode, autofree or you |
| Holds | Numbers, bools, runes, structs, fixed arrays, pointers | Array buffers, map tables, strings, escaped values |
| Shared between calls | No | Yes, through headers and pointers |

## Exercises

1. Predict where `x := 5`, `[2]int{}` and `[1, 2, 3]` live, then explain each.
2. Write a function that returns a string built locally, and explain why the string survives the return.

## Next

[Garbage Collection](ch04-02-garbage-collection.md)
