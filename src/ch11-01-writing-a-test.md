# Writing a Test

A test lives in a file whose name ends in `_test.v`, in a function whose name
starts with `test_`:

```v ignore
// math_test.v
module main

fn add(a int, b int) int {
    return a + b
}

fn test_add() {
    assert add(2, 3) == 5
    assert add(-1, 1) == 0
}
```

Run the file, or the directory:

```bash
v math_test.v
v test .
```

A `_test.v` file is compiled as its own program, so it does not affect the
normal build at all. `v test .` walks the directory tree and runs every
`_test.v` file below it.

## What an assert prints

An `assert` checks that its expression is true, and when it fails the program
aborts. The values on each side of a comparison are printed, so an unexpected
value names itself:

```v
fn parse_size(text string) int {
    assert text.len > 0, 'the size must not be empty'
    return text.int()
}

fn main() {
    println(parse_size('42'))
    println(parse_size('7'))
}
```
```output
42
7
```

That passes. A failing assert reports the expression, both values, and your
message. For `assert i < 1, 'assertion failed for i: ${i}'` with `i = 1`:

```console
FAIL: fn main.main: assert i < 1, 'assertion failed for i: ${i}'
   left value: i = 1
  right value: 1
      message: assertion failed for i: 1
V panic: Assertion failed...
```

The message is any string expression, so it can interpolate the loop variable.
