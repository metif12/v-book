# Testing with v test

Tests are executable documentation: they show what the code is supposed to do and fail when it stops doing it. V ships a test runner, so there is nothing to install.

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

## Going deeper

- Tests run in parallel by default, so they must not depend on each other's order or on shared files.
- A test that returns `!` or `?` can propagate errors instead of asserting them.
- The full chapter - coverage, benchmarks, assert attributes, project layout - is [Chapter 11: Testing](ch11-testing.md).

## Common mistakes

| Mistake | What happens | Fix |
|---|---|---|
| Function named `add_test()` | Never discovered as a test | Name it `test_add()` |
| File named `tests.v` | Not picked up | Rename to `tests_test.v` |
| Test function with parameters | Not run | Take no arguments |
| Asserting `assert x = 1` | Assignment, not comparison | Use `==` |

## Exercises

1. Write a `div(a int, b int) int` and a test for it, including what happens when `b` is 0.
2. Break an assertion on purpose and read the failure report.
3. Test a function that returns `?int`: assert `none` and a real value.

## Next

[Chapter 3: Common Concepts](ch03-common-concepts.md)
