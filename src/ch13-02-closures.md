# Closures

A closure is a function that uses variables from outside. V requires them to be
listed in square brackets after `fn`:

```v
fn main() {
    mut count := 0
    inc := fn [mut count] () int {
        count++
        return count
    }
    println(inc())
    println(inc())
    println(count)
}
```
```output
1
2
0
```

The capture is a **copy**. `inc` owns its own `count` and increments it, which
is why it prints 1 and 2 - while `count` in `main` is still 0. Capturing does
not share state back.

A closure that is returned keeps its captured copy alive:

```v
fn make(start int) fn () int {
    mut n := start
    return fn [mut n] () int {
        n++
        return n
    }
}

fn main() {
    c := make(10)
    println(c())
    println(c())
}
```
```output
11
12
```
