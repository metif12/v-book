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

## Your first test

A test lives in a file whose name ends with `_test.v`, next to the code it tests, and each test is a function whose name starts with `test_`:

```v
fn add(a int, b int) int {
    return a + b
}

fn test_add() {
    assert add(2, 3) == 5
    assert add(-1, 1) == 0
}
```

Run it from the project root:

```bash
v test .
```


## Running tests

| Command | Runs |
|---|---|
| `v test .` | Every `_test.v` file under the current directory |
| `v test path/` | Every test in that directory tree |
| `v path/add_test.v` | One test file directly (how you reproduce a single failure) |


## Reading a failure

When an assertion fails, V shows the file, the line, the function, the
expression and both sides:

```text
FAIL  [2/2] ... add_test.v
add_test.v:7: fn test_add
   > assert add(-1, 1) == 1
     Left value (len: 1): `0`
    Right value (len: 1): `1`
```

The left value is what the expression produced (`0`); the right is what the
test expected (`1`). The fix is either the code or the expectation - here the
test was wrong: `-1 + 1` is `0`.


## A passing run

```text
---- Testing... ----------------------------------------------------------------
OK      76.210 ms .../add_test.v
--------------------------------------------------------------------------------
Summary for all V _test.v files: 1 passed, 1 total. Elapsed time: 794 ms, on 1 job.
```

Timings change on every run; the summary line - `1 passed, 1 total` - is what matters.


## How tests are found

- The file must end in `_test.v`.
- The function must start with `test_` and take no arguments.
- Test files belong to the same module as the code beside them, so helpers are callable directly, without imports.


## Assertions

`assert` is the heart of a test: it checks an expression and aborts the test
with a report when it is false.

```v
fn test_strings() {
    s := 'V book'
    assert s.contains('book')
    assert s.len == 6
}
```

Anything that is `bool` can be asserted: comparisons, membership (`x in arr`), `is` type checks, calls to functions returning `bool`.

