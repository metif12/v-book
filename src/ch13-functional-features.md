# Chapter 13: Functional Features

V is not a functional language, but it borrows the parts that make code
shorter: functions are values, they can be passed to other functions, and they
can carry variables from the scope where they were written.

## Functions are values

A function type is written like its signature - `fn (int) int` is "a function
taking an `int` and returning an `int`":

```v
fn double(x int) int {
    return x * 2
}

fn apply(f fn (int) int, x int) int {
    return f(x)
}

fn main() {
    println(apply(double, 21))
}
```
```output
42
```

## Anonymous functions

A function literal has no name:

```v
fn main() {
    add := fn (a int, b int) int {
        return a + b
    }
    println(add(2, 3))
}
```
```output
5
```

## Closures capture copies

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

## Array methods

Arrays accept functions, which covers most of what you would otherwise write as a loop:

```v
fn main() {
    nums := [1, 2, 3, 4, 5]
    doubled := nums.map(fn (x int) int {
        return x * 2
    })
    println(doubled)
    evens := nums.filter(fn (x int) bool {
        return x % 2 == 0
    })
    println(evens)
    println(nums.any(fn (x int) bool {
        return x > 4
    }))
    println(nums.all(fn (x int) bool {
        return x > 0
    }))
}
```
```output
[2, 4, 6, 8, 10]
[2, 4]
true
true
```

## Sorting with a comparator

`sort()` orders comparable elements; `sort_with_compare` lets you decide. The comparator receives pointers and returns negative, zero or positive:

```v
fn main() {
    mut nums := [3, 1, 2]
    nums.sort()
    println(nums)
    nums.sort_with_compare(fn (a &int, b &int) int {
        return *b - *a
    })
    println(nums)
}
```
```output
[1, 2, 3]
[3, 2, 1]
```

## Function types

A `type` declaration can name a function signature, which makes a callback's shape part of the function's type:

```v
type Filter = fn (int) bool

fn keep(xs []int, f Filter) []int {
	mut out := []int{}
	for x in xs {
		if f(x) {
			out << x
		}
	}
	return out
}

fn is_even(x int) bool {
	return x % 2 == 0
}

fn main() {
	println(keep([1, 2, 3, 4], is_even)) // [2, 4]
}
```

V duck-types function types: any function with a compatible signature can be passed where `Filter` is expected, with no cast. `Filter(is_even)` is allowed but purely informational.

## Going deeper

- There is no `reduce` on arrays - use a loop or your own helper.
- The capture list is mandatory: using an outer variable without listing it is a compile error.
- Captures are copies, so to share state capture something reference-like (an array or a map) or use a struct with methods.
- Function types work as parameters, struct fields and return types - that is how callbacks are built.
- A closure's captured values live as long as the closure itself, even after the function that created it returns.

## Common mistakes

| Mistake | What happens | Fix |
|---|---|---|
| Using an outer variable without listing it | Compile error: must be explicitly listed as inherited variable | Write `fn [x] () { ... }` |
| Expecting a capture to write back | The outer variable is unchanged | Return the value, or capture a shared container |
| Calling `nums.reduce(...)` | Unknown function | Use a loop |
| Comparator takes `int` instead of `&int` | Type mismatch | Use `fn (a &int, b &int) int` |

## Reference

| Form | Meaning |
|---|---|
| `fn (int) int` | A function type |
| `fn (x int) int { ... }` | An anonymous function |
| `fn [x, mut y] () { ... }` | A closure with captures |
| `arr.map(fn (x T) U { ... })` | Transform each element |
| `arr.filter(fn (x T) bool { ... })` | Keep matching elements |
| `arr.any(...)` / `arr.all(...)` | Does one / do all match |
| `arr.sort_with_compare(fn (a &T, b &T) int)` | Custom ordering |

## Exercises

1. Write `fn apply_all(xs []int, f fn (int) int) []int` that maps `f` over the array.
2. Build a counter closure and explain why the outer variable does not change.
3. Sort an array of strings by length with `sort_with_compare`.

## Next

[Chapter 14: Concurrency](ch14-concurrency.md)
