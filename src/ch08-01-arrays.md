# Arrays

Arrays are the workhorse collection of V. An array is a contiguous, growable
sequence of values of one type, written `[]T` - and it is the type you will use
for almost every list in a program. This page covers the dynamic array, the
fixed-size array, slices, and the methods that make them pleasant to work with.

## The basics

An array literal lists its elements in square brackets. `<<` appends, `.len`
counts, and `[i]` reads one element:

```v
fn main() {
    mut names := []string{}
    names << 'Ada'
    names << 'Grace'
    println(names)
    println(names.len)
    println(names[0])
}
```
```output
['Ada', 'Grace']
2
Ada
```

The type can always be written out: `[]int`, `[]string`, `[][]f64` (an array of
arrays). The element type is inferred from the literal or from the values you
append.

### Creating with a size

`[]T{len: n}` creates `n` zero values, `init:` fills them, and `cap:` reserves
room without changing the length:

```v
fn main() {
    zeros := []int{len: 3}
    sevens := []int{len: 3, init: 7}
    roomy := []int{cap: 10}
    println(zeros)
    println(sevens)
    println(roomy.len)
    println(roomy.cap)
}
```
```output
[0, 0, 0]
[7, 7, 7]
0
10
```

### Bounds checking

Indexing is checked. Reading or writing past the end panics instead of touching
whatever happens to be in memory:

```v ignore
fn main() {
    a := [1, 2, 3]
    println(a[3]) // V panic: array.get: index out of range (i,a.len):3, 3
}
```

That panic is the point: an out-of-range index is a loud bug, not a silent one.

### Iterating

`for v in a` yields values, `for i, v in a` yields the index too, and
`for mut v in a` yields a mutable reference to each element:

```v
fn main() {
    mut nums := [10, 20, 30]
    for n in nums {
        println(n)
    }
    for i, n in nums {
        println('${i}: ${n}')
    }
    for mut n in nums {
        n *= 2
    }
    println(nums)
}
```
```output
10
20
30
0: 10
1: 20
2: 30
[20, 40, 60]
```

## Slices

A slice is a view into an array's elements, written with a range:

```v
fn main() {
    data := [1, 2, 3, 4, 5]
    println(data[1..4])
    println(data[..2])
    println(data[3..])
    println(data[..])
}
```
```output
[2, 3, 4]
[1, 2]
[4, 5]
[1, 2, 3, 4, 5]
```

The start is inclusive and the end is exclusive, so `data[1..4]` holds
elements 1, 2 and 3. `a[n]` drops the first `n` and `..n` stops at `n`.

### Negative indexes and the `#` gate

Plain indexing rejects negative numbers (`error: negative index -1`). A `#`
between the array and the bracket enables the from-the-end form:

```v
fn main() {
    a := [0, 1, 2, 3, 4, 5, 6, 7, 8, 9]
    println(a#[-1])
    println(a#[-3..])
    println(a#[..-3])
    println(a#[20..30])
}
```
```output
9
[7, 8, 9]
[0, 1, 2, 3, 4, 5, 6]
[]
```

`a#[-1]` is the last element, `a#[-3..]` is the last three, and `a#[..-3]`
drops the last three. On a slice the `#` form also clamps: `a#[20..30]` on a
10-element array is an empty array, not a panic.

### Slices share memory

A slice points into the parent's buffer. Writing through it writes the parent:

```v
fn main() {
    mut a := [1, 2, 3, 4, 5]
    mut s := unsafe { a[1..4] }
    s[0] = 99
    println(a)
    s << 6
    println(a)
    println(s)
}
```
```output
[1, 99, 3, 4, 5]
[1, 99, 3, 4, 5]
[99, 3, 4, 6]
```

`s[0] = 99` changed `a[1]`. Appending is different: `s << 6` grows the slice,
which clones the backing store first, so `a` is untouched. The `unsafe` block
is only there to keep the example quiet - V prints a notice when a slice is
taken from a mutable array (or into a mutable variable), because a later append
will clone. Use `.clone()` when you want an independent copy from the start:

```v
fn main() {
    a := [1, 2, 3]
    b := a.clone()
    println(b)
}
```
```output
[1, 2, 3]
```

## Fixed size arrays

`[N]T` is an array whose length is part of its type. It does not grow, and it is
a value: assigning it copies the whole thing.

```v
fn main() {
    mut f := [3]int{init: 1}
    mut g := f
    g[0] = 9
    println(f)
    println(g)
}
```
```output
[1, 1, 1]
[9, 1, 1]
```

`f` stayed `[1, 1, 1]` while `g` became `[9, 1, 1]`. Use a fixed array for a
buffer whose size is part of the specification - a 4-byte header, a colour
triple - and `[]T` for everything that grows.

Two details are easy to trip over: a fixed array is initialized with `{}` or
`{init: value}`, not with a list (`[3]int{1, 2, 3}` is an error:
`array initializer elements must use square brackets`), and slicing one gives a
normal dynamic array: `f[1..]` is a `[]int`.

## Methods worth memorising

The array methods cover most of what a program does to a list:

```v
fn main() {
    mut nums := [5, 3, 9, 1]
    nums.sort()
    println(nums)
    nums.sort(a > b)
    println(nums)
    println(nums.index(9))
    println(nums.index(42))
    println(nums.contains(3))
    println(nums.filter(it % 2 == 0))
    println(nums.map(it * 2))
    println(nums.any(it == 3))
    println(nums.all(it > 0))
    println(nums.count(it > 3))
    println(['a', 'b'].join('-'))
}
```
```output
[1, 3, 5, 9]
[9, 5, 3, 1]
0
-1
true
[]
[18, 10, 6, 2]
true
true
2
a-b
```

`it` is the current element in `filter`, `map`, `any`, `all` and `count`.
`sort()` sorts ascending and `sort(a > b)` descending. `index` returns `-1`
when the value is missing.

Inserting and removing shift the elements around:

```v
fn main() {
    mut a := [3, 1, 2]
    a.insert(1, 9)
    a.prepend(0)
    println(a)
    println(a.pop())
    a.pop_left()
    a.delete(0)
    println(a)
}
```
```output
[0, 3, 9, 1, 2]
2
[9, 1]
```

`pop` removes the last element, `pop_left` the first, `delete(i)` the element at
`i`. `reverse()` returns a reversed copy and `reverse_in_place()` reverses the
array itself.

## The arrays module

The standard library's `arrays` module holds the algorithms that do not belong
on every array: searching, folding, chunking, set-like operations.

```v
import arrays

fn main() {
    println(arrays.sum([1, 2, 3])!)
    println(arrays.max([3, 1, 2])!)
    println(arrays.binary_search([1, 3, 5, 7], 5)!)
}
```
```output
6
3
2
```

Functions that can fail return a result, so they are unwrapped with `!`; the
full list is in `v doc arrays`.

## Going deeper

- **An array variable is a header, not the data.** It holds a pointer, a
  length and a capacity. `mut b := a` copies the header, so `b[0] = 99` is
  visible through `a` too. `.clone()` copies the buffer.
- **V's ownership checks stop unsafe aliasing.** Copying an array from an
  immutable variable into a `mut` one is rejected:
  `` `c` aliases mutable data from an immutable value, clone it first (or use `unsafe`) ``.
- **Capacity grows geometrically.** Appending doubles the capacity when the
  array is full (2, 4, 8, 16...), which is why `<<` is cheap on average:

  ```v
  fn main() {
      mut a := []int{}
      for i in 0 .. 5 {
          a << i
      }
      println(a.len)
      println(a.cap)
  }
  ```
```output
5
8
```

- **Appending an array appends its elements.** `a << b` where both are `[]int`
  extends `a` with all of `b`, and `[0, ...a, 5]` spreads an array inside a
  literal:

  ```v
  fn main() {
      mut a := [1, 2]
      b := [3, 4]
      a << b
      println(a)
      println([0, ...a, 5])
  }
  ```
```output
[1, 2, 3, 4]
[0, 1, 2, 3, 4, 5]
```

- **`join` is for strings.** `['a', 'b'].join('-')` works because the element
  type is `string`; `[1, 2].join('-')` is `unknown function: join`. Convert
  first with `.map(it.str())`.

## Common mistakes

| Mistake | What happens | Fix |
|---|---|---|
| Reading `a[a.len]` | `V panic: array.get: index out of range` | Index only `0 .. a.len - 1` |
| `a[-1]` | `error: negative index -1` | Use `a#[-1]` |
| `[1, 2].join('-')` | `unknown function: join` | Map to strings first |
| Appending to an immutable array | `a` is immutable, declare it with `mut` | `mut a := ...` |
| Expecting `b := a` to copy | Both names share the buffer | Use `a.clone()` |
| Appending to a slice and expecting the parent to grow | The slice clones its buffer | Keep the parent, or use the slice's result |
| `[3]int{1, 2, 3}` | `array initializer elements must use square brackets` | `[3]int{}` then assign, or `{init: 7}` |

## Reference

| Form | Meaning |
|---|---|
| `[]T{}` / `[]T{len: n}` / `[]T{len: n, init: v}` / `[]T{cap: n}` | Create a dynamic array |
| `[N]T{}` / `[N]T{init: v}` | Create a fixed array |
| `a << v` | Append one element (or all elements of an array) |
| `a[i]`, `a[i] = v` | Checked index |
| `a#[-1]` | Index from the end |
| `a[1..3]`, `a[..3]`, `a[1..]`, `a[..]` | Slice |
| `a#[..-3]`, `a#[-3..]` | Slice from the end (clamped) |
| `a.len`, `a.cap` | Length and capacity |
| `a.clone()` | Independent copy |
| `for v in a`, `for i, v in a`, `for mut v in a` | Iterate |
| `a.sort()`, `a.sort(a > b)` | Sort ascending / with a comparator |
| `a.filter(it > 0)`, `a.map(it * 2)`, `a.any(...)`, `a.all(...)`, `a.count(...)` | Functional helpers |
| `a.contains(v)`, `a.index(v)` | Search (`index` is `-1` when missing) |
| `a.insert(i, v)`, `a.delete(i)`, `a.prepend(v)`, `a.pop()`, `a.pop_left()` | Modify by position |

## Exercises

1. Write a function that returns the largest element of `[]int` without using
   `sort`.
2. Build a `[][]int` matrix and write a function that transposes it.
3. Using `filter` and `map` only, turn `[1, 2, 3, 4, 5]` into `[4, 8]`.

## Next

[Maps](ch08-02-maps.md)
