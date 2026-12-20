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
## Reading code through the compiler

Three commands answer questions about a codebase without reading every file:

```bash
v ast -p site/main.v        # the AST of one file as JSON
v where fn main -mod main   # where a symbol is declared
v mod why veb               # which import chain pulls in a module
```

`v ast` without `-p` writes `site/main.json` instead of printing. `v where`
takes a kind (`fn`, `struct`, `method`, `enum`, `const`, ...) and a name, and
searches vlib too unless `-mod main` keeps it to the project. `v mod why`
prints one module per line, from the project down to the one you asked about;
for a module nothing imports it says so, which is the case worth acting on.

## Project hygiene

```bash
v missdoc src/             # public functions with no documentation comment
v missdoc -p src/          # include private functions
v check-md README.md       # are the ```v blocks in this markdown correct?
v bump --patch             # bump the version in v.mod (--minor, --major)
v git-fmt-hook status      # is the pre-commit format hook installed?
v git-fmt-hook install     # install it
```

`v missdoc --verify` exits non-zero when documentation is missing, which is the
CI form. `v check-md` compiles the V examples in a markdown file - the same idea
as this book's own `tools/code_check.vsh` - and reports blocks that are broken
or unformatted. `v bump` finds the first version-looking line in `v.mod` (or in
the files you name) and increments it.

## Embedding files

`v bin2v` turns arbitrary files into V constants, so a program can carry its
images and fonts instead of reading them from disk:

```bash
v bin2v -m main -w assets.v logo.png font.ttf
```

The generated file holds `logo_png` and `logo_png_len` (private constants, so
generate it into the module that uses them). Without `-w` the source goes to
stdout. For one file, `$embed_file('logo.png')` does the same at compile time.

## Checking a build

`-check` is a build flag: it scans, parses and checks every function without
producing a binary.

```bash
v -check .          # the whole project
v -check main.v     # one file
```

It is the fast answer to "does this still compile", and it is what an editor
runs on save. It does not catch errors that only appear during C compilation or
linking - for that you need a real build.

## Cross-compilation

V can compile code for other operating systems and architectures from one
machine:

```bash
v -os windows main.v
v -os linux main.v
v -os macos main.v
v -os linux -arch amd64 main.v
v -os linux -arch arm64 main.v
```

[Cross-Compilation and Deployment](ch18-cross-compilation-and-deployment.md)
covers production builds and the release pipeline.

## Keeping up: v up and v clean

`v up` updates the V compiler from GitHub, then checks the bundled TinyCC for
updates and clears stale caches when something changed:

```bash
v up
v up -prod      # build the updated compiler with optimizations
```

A build leaves its executable next to the sources, named after them. `v clean`
removes exactly that name, and nothing else:

```bash
v clean .                # remove the binary a `v .` build would write
v clean -n .             # show what it would do
```

Builds are cached per module by default: unchanged modules reuse their parsed
declarations and native objects, which is why the second build of a project is
much faster. `-nocache` disables that for one build, and `v wipe-cache` removes
the cache when you suspect it is stale. (The old `-usecache` flag is gone:
caching is simply on.)

