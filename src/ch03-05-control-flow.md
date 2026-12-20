# Control Flow

Programs decide and repeat. V has three tools for that: `if`, `for`, and
`match` (which gets its own page in
[Enums and Sum Types](ch06-enums-and-sum-types.md)).

## If

The condition must be a `bool`, braces are always required, and the parentheses
of C-like languages are optional:

```v
fn main() {
    age := 25
    if age >= 18 {
        println('Adult')
    } else if age >= 13 {
        println('Teenager')
    } else {
        println('Minor')
    }
}
```
```output
Adult
```

There is no truthiness: `if 1 {` or `if 'text' {` does not compile. Compare
explicitly - `if items.len > 0 {` instead of `if items.len {`.

## If as an expression

An `if` produces a value, so it can initialize a variable or sit inside another
expression:

```v
fn main() {
    age := 25
    category := if age >= 18 { 'adult' } else { 'minor' }
    println(category)
    println(if age % 2 == 0 { 'even' } else { 'odd' })
}
```
```output
adult
odd
```

Both branches must produce the same type.

## For

V has one loop keyword, `for`, with several shapes:

| Shape | Iterates over |
|---|---|
| `for {}` | forever - leave with `break` |
| `for i := 0; i < n; i++ {}` | C-style counter |
| `for i in 0 .. n {}` | a range, `n` excluded |
| `for x in arr {}` | array values |
| `for i, x in arr {}` | array index and value |
| `for k, v in m {}` | map key and value |

```v
fn main() {
    for i in 0 .. 3 {
        println(i)
    }
    fruits := ['apple', 'banana']
    for i, fruit in fruits {
        println('${i}: ${fruit}')
    }
    m := {'a': 1}
    for k, v in m {
        println('${k}=${v}')
    }
}
```
```output
0
1
2
0: apple
1: banana
a=1
```

`0 .. 3` is `0, 1, 2`: the upper bound is not included.

The C-style form is there when you need a counter you control yourself:

```v
fn main() {
    for i := 0; i < 3; i++ {
        println(i)
    }
}
```
```output
0
1
2
```

## Break and continue

`break` leaves the loop, `continue` jumps to the next iteration:

```v
fn main() {
    nums := [1, 2, 3, 4, 5]
    mut total := 0
    for n in nums {
        if n == 4 {
            break
        }
        if n % 2 == 0 {
            continue
        }
        total += n
    }
    println(total)
}
```
```output
4
```

That adds 1 and 3, then stops at 4: the total is 4.

An infinite loop with a `break` is a normal way to write "repeat until":

```v
fn main() {
    mut guard := 0
    for {
        guard++
        if guard == 2 {
            break
        }
    }
    println(guard)
}
```
```output
2
```

## Match

A `match` picks a branch by value and is checked for exhaustiveness over enums:

```v
fn main() {
    color := 'blue'
    match color {
        'red' { println('Red!') }
        'blue' { println('Blue!') }
        else { println('Other color') }
    }
}
```
```output
Blue!
```

See [Pattern Matching](ch06-03-pattern-matching.md) for ranges, types and sum
types in patterns.

## The `in` operator

`in` tests membership in an array or a map key:

```v
fn main() {
    x := 3
    println(x in [1, 2, 3])
    ages := {'ada': 36}
    println('ada' in ages)
    println('bob' in ages)
}
```
```output
true
true
false
```

## Defer

A `defer` block runs when the surrounding scope ends - on the normal path, on `return`, and even when a function unwinds on an error - so cleanup stays next to the code that needs it:

```v
import os

fn main() {
	mut f := os.create('demo.txt')!
	defer { f.close() }
	f.writeln('hello')!
	println('written')
}
```

Several defers in one scope run in reverse order (the last registered runs first), and inside a loop each iteration's defer runs at the end of that iteration, not at the end of the function.

## Goto

`goto` jumps to a label in the same function. It needs `unsafe`, because the jump can skip a variable's initialization or land in code whose memory is already freed:

```v ignore
if ready {
	unsafe {
		goto done
	}
}
// ...
done:
```

Prefer a loop, or a labelled `break`/`continue` to leave a nested loop. V keeps `goto` mainly for translating low-level C.

## Going deeper

- A range `a .. b` with `a > b` runs zero times, which makes `for i in 0 .. n`
  safe for `n == 0`.
- Map iteration order is not guaranteed. Sort the keys if the order matters.
- `for x in arr` copies each element into `x`. To change the array itself,
  index it (`for i in 0 .. arr.len { ... arr[i] ... }`) or use a `mut` element
  form - the details are in [Collections](ch08-collections.md).

## Common mistakes

| Mistake | Why | Fix |
|---|---|---|
| `if x {` with a number | V has no truthiness | `if x != 0 {` |
| `if x = 1 {` | `=` assigns; the condition needs a bool | `if x == 1 {` |
| Expecting `0 .. 5` to include 5 | The end is exclusive | Use `0 .. 6` |
| Relying on map order | Iteration order may change | Sort the keys |

## Exercises

1. Print the even numbers from 0 to 20 with a range loop.
2. Find the first number in an array that is divisible by 7, using `break`.
3. Rewrite a C-style loop as a range loop, and explain when the C-style form is still needed.

## Next

[Variables and Types](ch03-06-by-example-variables-and-types.md)
