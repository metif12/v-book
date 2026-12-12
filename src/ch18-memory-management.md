# Chapter 18: Memory Management Deep Dive

## GC modes

V provides several memory management strategies, each suited to different use cases.

| Mode | Flag | Use case |
|------|------|----------|
| Boehm GC | `-gc boehm` | General purpose |
| Autofree | `-autofree` | Automatic freeing |
| None | `-gc none` | Manual management |
| Prealloc | `-prealloc` | Arena allocation |

## Stack vs heap

V automatically decides where to allocate memory. Small, short-lived values stay on the stack. Larger or escaped values go to the heap.

```v
fn stack_example() int {
    x := 42
    y := x * 2
    return y
}

fn heap_example() []int {
    data := []int{len: 100, init: 0}
    return data
}

fn main() {
    a := stack_example()
    b := heap_example()
    println(a)
    println(b.len)
}
```
```output
84
100
```

## Autofree mode

Autofree automatically frees memory when variables go out of scope. It uses reference counting for heap allocations.

```v
fn create_user(name string) string {
    greeting := 'Hello, ${name}!'
    return greeting
}

fn main() {
    msg := create_user('World')
    println(msg)
}
```
```output
Hello, World!
```

## -gc none and manual memory

With `-gc none`, V disables garbage collection. You must manually manage memory using `free`.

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

## -prealloc arena allocation

Prealloc uses arena allocation for better performance in tight loops. Allocations are freed in bulk.

```v
fn process_items(count int) int {
    mut total := 0
    $if prealloc {
        for i in 0 .. count {
            total += i * i
        }
    } $else {
        for i in 0 .. count {
            total += i * i
        }
    }
    return total
}

fn main() {
    result := process_items(10000)
    println(result)
}
```
```output
333283335000
```

## Unsafe code

The `unsafe` block allows operations that bypass V's safety guarantees, such as pointer arithmetic and direct memory access.

```v
fn main() {
    x := 42
    p := unsafe { &x }
    println(p)
    unsafe {
        q := p + 1
        println(q)
    }
}
```

### Pointer arithmetic

```v
fn main() {
    arr := [10, 20, 30, 40, 50]
    unsafe {
        p := &arr[0]
        first := p[0]
        second := p[1]
        third := p[2]
        println('${first} ${second} ${third}')
    }
}
```
```output
10 20 30
```

## Performance tuning

Choosing the right memory management mode can significantly impact performance.

### Benchmarking different modes

```v
fn benchmark_allocations(iterations int) i64 {
    sw := i64(0)
    $if boehm ? {
        sw = i64(1)
    }
    $if autofree ? {
        sw = i64(2)
    }
    $if prealloc ? {
        sw = i64(3)
    }
    return sw
}

fn main() {
    mode := benchmark_allocations(1000000)
    println('Mode: ${mode}')
}
```
```output
    1 | fn benchmark_allocations(iterations int) i64 {
      |                          ~~~~~~~~~~
    2 |     sw := i64(0)
    3 |     $if boehm ? {
Mode: 0
```

### Optimizing data structures

```v
struct Point {
    x f64
    y f64
}

fn sum_points(points []Point) f64 {
    mut total := 0.0
    for p in points {
        total += p.x + p.y
    }
    return total
}

fn main() {
    points := []Point{len: 10000, init: Point{x: 1.0, y: 2.0}}
    result := sum_points(points)
    println(result)
}
```
```output
30000.0
```

## Summary

In this chapter, you learned about memory management modes, stack vs heap allocation, autofree, manual memory management, prealloc, unsafe code, and performance tuning. In the next chapter, we'll explore tooling.
