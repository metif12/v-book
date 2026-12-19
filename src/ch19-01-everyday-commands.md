# Everyday Commands

Formats V source code. `v fmt` writes the formatted source to standard output,
so `-w` is what changes the file:

```bash
v fmt -w .                  # every V file here and below
v fmt -w main.v             # one file
cat main.v | v fmt          # from stdin, to stdout
v fmt -diff main.v          # show what would change
v fmt -l .                  # list the files that need formatting
v fmt -verify .             # check without writing: the CI form
```

`-verify` and `-c` both check, `-c` being the quicker of the two and `-verify`
the more precise. `-w` is what you want on save. To leave a block of code
exactly as written, wrap it in `// vfmt off` and `// vfmt on`.

By default `v fmt` also migrates the removed `json` module to `json2`; pass
`-no-migrate-json2` to leave imports alone.

## v vet

Reports suspicious code constructs. It is about correctness and shape, not
compilation, so run it before `v test`:

```bash
v vet .                     # report on the whole project
v vet -W .                  # exit 1 even for warnings: use it in CI
v vet -F .                  # also flag empty and very long functions
v vet -I .                  # suggest functions that could be inlined
v vet -r .                  # find repeated pieces of code
```

It also flags style slips such as space indentation, which makes it a cheap
second pair of eyes on a file that has not been through `v fmt` yet.

## v test

Runs the `_test.v` files of a directory or a file:

```bash
v test .
v test mymodule/mymodule_test.v
```

`test_` functions are called automatically, and `assert` inside them records
the failure with its location.

### Running a specific test

`-run-only` takes a glob pattern, and only the `test_` functions that match run.
A file with no matching function is skipped:

```bash
v test . -run-only test_parse*
v test . -run-only test_foo,test_bar
```

Globs support `*` and `?` - they are not regular expressions. A typo in the
pattern matches nothing, and V still reports success, so check the total.

### More test options

```bash
v -stats test .             # per-test timing and assertion counts
VTEST_ONLY=strings v test . # only test files whose path contains "strings"
```

## v doc

Generates the documentation of a module from its doc comments. A module is
named rather than pointed at:

```bash
v doc strings
v doc os File
v doc -o docs/ strings
v doc -f markdown -o stdout strings
```

`v vlib-docs` renders the documentation of every standard library module at
once. `-all` includes private declarations, `-os cross` documents every
platform's symbols, and `-check-examples` compiles the examples in the doc
comments without running them.
