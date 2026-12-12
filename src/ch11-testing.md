# Chapter 11: Testing

V's test framework is built in: a `_test.v` file, functions that start with
`test_`, and one command. There is no test runner to install, no assertion
library to choose, and no test doubles to wire.

## The shape of a test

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

## Test files in detail

A test file usually declares the same module as the code it tests, so it can
call private functions:

```v ignore
// math_test.v
module main

fn test_add() {
    assert add(2, 3) == 5
}
```

Two functions run around the whole suite: `testsuite_begin` before the first
test and `testsuite_end` after the last - the place to open a shared fixture
and close it again.

A test function may return an error. If the error propagates out of the
function, the test fails, which makes it possible to test the failure path
without asserting on the error's type:

```v ignore
// suite_test.v
module main

import os

fn test_reads_fixture() ! {
    content := os.read_file('testdata/input.txt')!
    assert content.len > 0
}
```

A folder named `testdata` next to your `_test.v` files is ignored by the test
runner, so it can hold fixtures: text files to parse, V sources that are
deliberately broken, and anything else a test needs to read. `@VEXE` holds the
path to the compiler, so a test can locate the toolchain it runs under:

```v ignore
import os

fn test_compiler_exists() {
    assert os.exists(@VEXE)
}
```

## Running a subset

```bash
v test .                          # everything below this folder
v test math_test.v                # one file
v -stats test .                   # per-test timing and assertion counts
v test . -run-only test_add       # only the matching glob pattern
```

`-run-only` takes a comma separated list of glob patterns. Without a wildcard
a pattern matches a test name exactly; `test_add*` matches `test_add` and
`test_add_negative`. A `_test.v` file with no matching function is skipped
entirely.

`-stats` reports each test by name, its time, and how many assertions it made:

```console
OK    [1/3]     0.000 ms     1 assert | main.test_add()
OK    [2/3]     0.000 ms     1 assert | main.test_add_negative()
FAIL  [3/3]     0.000 ms     1 assert | main.test_fails_on_purpose()
```

## Going deeper

**Asserts can keep going.** While prototyping, an assert that aborts hides
everything after the first failure. Tag the function with
`@[assert_continues]` and every failing assert prints and the function carries
on:

```v
@[assert_continues]
fn check(values []int) {
    assert values.len > 2
    assert values[0] == 1
}

fn main() {
    check([1, 2, 3])
    println('all checks done')
}
```
```output
all checks done
```

A failing run reports each assert instead of stopping at the first one:

```console
FAIL: fn main.check: assert values.len > 2
   left value: values.len = 2
  right value: 2
FAIL: fn main.check: assert values[0] == 0
   left value: values[0] = 1
  right value: 0
```

The attribute works in test functions too: a failing test with it reports
every failed assert, not just the first.

**Asserts disappear from production builds.** Every `assert` is removed when
the program is compiled with `-prod`. Asserts document an invariant during
development; they are not a validation layer. A program that relies on an
assert to reject bad input has no such check in production.

**`-stats` counts assertions per test.** The count in the report is the number
of asserts that ran in that function, which is a quick way to spot a test that
returns early.

## Common mistakes

| Mistake | What happens | Fix |
|---|---|---|
| File not named `_test.v` | `v test` ignores it | Rename to `name_test.v` |
| Function not named `test_` | It is not run | Prefix it with `test_` |
| `v -assert continues` | Unknown option | Use `@[assert_continues]` |
| Relying on an assert in production | `-prod` removes it | Validate explicitly |
| A test returning an error by accident | The test fails with "failed propagation" | Handle it, or assert on it |
| An assert without a message | The report shows only the expression | Add `, 'context ${x}'` |

## Reference

| Form | Meaning |
|---|---|
| `_test.v` | The suffix that marks a test file |
| `fn test_name()` | A test function |
| `assert cond, 'message'` | Check, abort on failure |
| `@[assert_continues]` | Report every failure and continue |
| `testsuite_begin` / `testsuite_end` | Run before/after the suite |
| `testdata/` | Fixture folder ignored by the runner |
| `@VEXE` | Path to the V compiler |
| `v test .` | Run every test below a directory |
| `v test file_test.v` | Run one test file |
| `v -stats test .` | Per-test timing and assertion counts |
| `v test . -run-only PAT` | Run matching tests only |
| `-prod` | Removes all asserts |

## Exercises

1. Write a `_test.v` file for a function you wrote earlier, with one test for
   the success path and one for the failure path.
2. Tag a test function `@[assert_continues]`, give it three asserts that all
   fail, and read the whole report.
3. Add a `testdata/` folder with a fixture file, and read it from a test.
