# Chapter 4: Ownership and Memory

Every program manages memory: it creates values, uses them, and eventually
must let them go. Languages differ in who is responsible for that last step.
V's answer is safe by default - a garbage collector - with explicit ways to
take control when you need it.

This chapter builds the mental model. The five sections go deeper:

- [Stack and Heap](ch04-01-stack-and-heap.md) - where values live.
- [Garbage Collection](ch04-02-garbage-collection.md) - the default policy for freeing memory.
- [Autofree](ch04-03-autofree.md) - freeing without a collector.
- [References](ch04-04-references.md) - how values are shared and changed.
- [Memory Internals](ch04-05-memory-internals.md) - layout, attributes and the collector reference.

## The model in one picture

Three questions cover the whole chapter:

1. **Where does a value live?** On the stack (fast, small, freed on return) or on the heap (dynamic, shared, freed by a policy).
2. **Who frees heap memory?** By default the Boehm garbage collector. You can choose `-gc none`, `-prealloc` or `-autofree` instead.
3. **Who may change a value?** Only a `mut` variable or `mut` argument - and for a struct field, only a field declared `mut`.

## Copying versus sharing

Value types copy on assignment:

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
    println(a)
    println(b)
}
```
```output
Point{
    x: 1
    y: 2
}
Point{
    x: 99
    y: 2
}
```

`a` is unchanged: `b` is an independent copy.

Arrays behave differently - the variable is a header pointing at a shared
buffer:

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

Both print `[99, 2, 3]`. Use `.clone()` when you want an independent array.
[References](ch04-04-references.md) explains the details.

## Choosing a memory policy

| Your situation | Use |
|---|---|
| An ordinary program, a server | The default GC - do nothing |
| A short-lived tool or batch job | `-gc none` |
| One-shot, single-threaded batch work | `-prealloc` |
| You cannot ship a collector | `-autofree` |
| Catch use-after-move at compile time | `-ownership` |
| You want to race-test | The default GC plus `-race` |

The modes are compared in [Garbage Collection](ch04-02-garbage-collection.md).

## New in 0.5.x

V 0.5.2 added VGC (a concurrent mark-and-sweep collector) and the optional
`-ownership` checker that rejects using a value after it has been moved. Both
are covered in [Garbage Collection](ch04-02-garbage-collection.md).

## Summary

You now know the shape of V's memory story: stack and heap placement, a GC by
default, optional manual modes, and `mut` controlling what can change. In the
next chapter we look at structs - the main way to group data in V.

## Next

[Chapter 5: Structs](ch05-structs.md)
