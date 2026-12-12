# Project Structure

A V project is a directory. V compiles the `.v` files in it, finds modules in its subdirectories, and reads a `v.mod` at the root when it needs to know the project's name and dependencies.

## The smallest project

```
my_project/
├── v.mod
└── main.v
```

```v
module main

fn main() {
    println('Hello World!')
}
```
```output
Hello World!
```

`module main` declares this file part of the executable module; `fn main()` is the entry point. From inside the folder, `v run .` builds and runs it.

## Modules are directories

A subdirectory is a module, and `module <name>` must match the directory name:

```
my_project/
├── main.v
├── math/
│   └── vector.v     // module math
└── text/
    └── wrap.v       // module text
```

```v ignore
import math

fn main() {
    println(math.add(2, 3))
}
```

V's own standard library follows the same rule: `vlib/os/` is `module os`. The module search path is the project folder first, then `vlib`, then the global module folders - which is why a local module shadows an installed package with the same name.

## v.mod

The manifest at the root. It is optional for a single file, and useful for anything published or depending on packages - see [v.mod](ch02-02-vmod.md).

## Tests live next to the code

A file ending in `_test.v` belongs to the same module and is run by `v test .`:

```
my_project/
├── math/
│   ├── vector.v
│   └── vector_test.v
```

## Creating a project

```bash
v init
```

`v init` scaffolds a project in the current directory (it asks a few questions): a `main.v` with Hello World, a `v.mod` named after the folder, and a `.gitignore`. `v new my_project` does the same in a new folder. Add `--agents-md` if you also want an `AGENTS.md` for AI coding agents.

## A real example: this book

```
v-book/
├── v.mod                # the project manifest
├── src/                 # the book's Markdown pages
├── site/                # the site generator (V)
├── tools/               # CI gates (V scripts)
├── static/              # CSS, JS, images
└── translations/        # 16 translated editions
```

`v run site` runs the generator in `site/`, which is a folder with `main.v` like any other runnable project.

## Going deeper

- `v run <dir>` runs the `main.v` of a directory - `v run .` for the current one.
- Only files in the same directory share a module; imports cross directories.
- Platform-specific code lives in `*_windows.v`, `*_linux.v` files - V picks the right ones automatically.
- Scripts with the `.vsh` extension are runnable tools, not project modules - that is how `tools/code_check.vsh` works.

## Common mistakes

| Mistake | What happens | Fix |
|---|---|---|
| `module foo` in a directory named `bar` | The import resolves to nothing | Rename the directory or the module |
| Two `main` functions in one module | Compile error | One entry point per program |
| Running `v run` inside a subdirectory | It builds that folder alone and fails if it has no entry point | Run from the project root |

## Exercises

1. Create a project with `v init`, add a `greet/` module and import it from `main.v`.
2. Run `v run .` from the root, then from inside `greet/`, and compare.
3. Where does `v test .` look for tests?

## Next

[v.mod](ch02-02-vmod.md)
