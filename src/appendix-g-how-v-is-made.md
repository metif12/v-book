# Appendix G: How V is Made

V is written in V. The compiler you run is a V program that compiles itself - a property called *self-hosting* - and the whole toolchain ships as source you can read.

## The pipeline

A compiler turns text into another program. V does it in stages, each a directory under `vlib/v/`:

| Stage | Directory | Job |
|---|---|---|
| Scan | `scanner/`, `token/` | Break source text into tokens |
| Parse | `parser/` | Build the syntax tree |
| Check | `checker/` | Type-check and report errors |
| Transform | `transform/`, `markused/` | Rewrite and prune the tree |
| Generate | `gen/` | Emit the target language |

The compiler that runs this pipeline is **V3**, which has been the default since
V 0.5.3. The older compatibility compiler and its `-new-compiler` flag were
removed in that release.

The output goes to one of the backends in `gen/`:

- `gen/c/` - the main C backend: V source becomes C, then a C compiler builds the binary.
- `gen/js/` - JavaScript output for `-b js`.
- `gen/amd64/`, `gen/arm64/` - native machine-code backends.
- `gen/wasm/` - WebAssembly.
- `gen/v/` - a V-to-V generator.

By default V compiles through C using the bundled TCC for fast builds; `-cc gcc` or `-cc clang` switches the C compiler, and `-b js` or `-b native` switches the backend.

You can see the generated C yourself:

```bash
v -o program.c program.v    # write the C instead of a binary
```

The same command pointed at the compiler's own source produces the compiler's C - which is how the bootstrap file below was made.

## Bootstrapping and v self

`vc/v.c` is a generated C version of the compiler, committed to the repository. It exists so that V can be built by a plain C compiler before any V compiler exists:

1. A C compiler builds `vc/v.c` into a working `v`.
2. That `v` compiles the real V sources.
3. `./v self` rebuilds the compiler from its own source.

## The command-line tools

| Directory | What it is |
|---|---|
| `cmd/v/` | The `v` front end: argument parsing and dispatch |
| `cmd/tools/` | The tools behind subcommands: `vpm`, `vcreate` (`v new`/`v init`), `vdoc`, and more |
| `vlib/v/driver/` | The compiler driver: runs the pipeline and the backends |

The tools are ordinary V programs: `v install` runs the `vpm` tool, exactly like the book's own `tools/` scripts.

## The test suite is the specification

V does not have a formal language specification yet. The reference is `doc/docs.md` plus the compiler's tests:

- `vlib/v/tests/` - language behaviour, one small program per feature.
- `vlib/v/parser/tests/`, `vlib/v/checker/tests/` - expected diagnostics.
- `vlib/v/slow_tests/` - larger, slower cases.

When documentation and implementation disagree, the compiler and its tests are the source of truth - which is why every claim in this book was checked against the compiler.

## Reading the source

The compiler is small enough to browse:

1. Start with `cmd/v/v.v` - the entry point.
2. Follow one command, for example `v run file.v`, into `vlib/v/driver/`.
3. Read `scanner` → `parser` → `checker` → `gen/c` in that order.

Every module under `vlib/` follows the same rules this book teaches: a directory is a module, and `module <name>` matches it.

## Next

[Appendix H: Exercises](appendix-h-exercises.md)
