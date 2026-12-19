# Test Files and Running Tests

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
