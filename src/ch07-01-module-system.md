# Module System

A V program is a set of modules. A module is a directory of `.v` files that
share one namespace: every declaration in that directory sees every other one,
regardless of which file it lives in. Imports connect modules, and the module
name is what you write before the dot.

That design is why a V project stays readable as it grows. You split code into
folders by responsibility, each folder gets one namespace, and a file can only
reach another folder through an explicit `import`.

## The basics

### A program is a module

Every `.v` file belongs to a module. The entry point is `fn main()` in the
`main` module, and a file without a module declaration is part of `main`:

```v
fn main() {
    println('hello from module main')
}
```
```output
hello from module main
```

Writing the declaration out is allowed too, and is useful when a file is not
obviously the entry point:

```v
module main

fn main() {
    println('explicit module main')
}
```
```output
explicit module main
```

### Importing a module

`import` brings another module into the file. You then call its public
declarations through the module name:

```v
import math

fn main() {
    println(math.sqrt(16))
    println(math.max(2, 7))
}
```
```output
4.0
7
```

An import is per file, not per project. Another file in the same module has to
write its own `import` if it wants to use `math` too.

### Your own module

A module is just a directory next to your code:

```
my_project/
├── v.mod
├── main.v
└── calc/
    ├── calc.v
    └── extra.v
```

`calc/calc.v` declares the module and marks what the outside may use with
`pub`:

```v ignore
module calc

pub const version = '1.0'

pub fn add(a int, b int) int {
    return a + b
}

fn secret() int {
    return 42
}
```

`calc/extra.v` is a second file in the same module. It shares the namespace, so
it calls `add` and `secret` without importing anything:

```v ignore
module calc

pub fn double(x int) int {
    return add(x, x)
}

pub fn answer() int {
    return secret()
}
```

`main.v` imports the directory by its module name:

```v ignore
import calc

fn main() {
    println(calc.add(2, 3))
    println(calc.double(4))
    println(calc.answer())
    println(calc.version)
}
```

### Running a project

There are two different commands, and the difference matters:

```bash
v run .          # compile every .v file in the main module directory
v run main.v     # compile just this file
```

`v run .` is the project command. If `main.v` calls a helper that lives in
`util.v`, only `v run .` sees it; `v run main.v` reports `unknown function:
helper`. Use `v run .` while developing a multi-file program.

### Selective imports and aliases

A full import is not the only form. Curly braces bring specific names into
scope, and `as` renames the module:

```v
import math as m

fn main() {
    println(m.abs(-3))
}
```
```output
3
```

```v
import math { max, min }

fn main() {
    println(max(2, 7))
    println(min(2, 7))
}
```
```output
7
2
```

A selective import is still a module import - the compiler checks that every
name you list exists and is public.

### Submodules

A directory inside a module directory is a submodule. Its module name is its
own directory name, and the import path joins them with a dot:

```
shapes/
├── shapes.v          module shapes
└── circle/
    └── circle.v      module circle
```

```v ignore
// shapes/circle/circle.v
module circle

import math

pub fn area(r f64) f64 {
    return math.pi * r * r
}

pub fn name() string {
    return 'circle'
}
```

```v ignore
// main.v
import shapes.circle

fn main() {
    println(circle.area(2))
    println(circle.name())
}
```

The import path is `shapes.circle`, but the name you call is the last segment:
`circle.area`, not `shapes.circle.area`.

### v.mod

`v.mod` marks the root of a project and describes it:

```v ignore
Module {
    name: 'my_project'
    description: 'My first V project'
    version: '0.1.0'
    license: 'MIT'
    dependencies: []
}
```

A plain build does not require it - `v run .` compiles a folder without one -
but VPM, `v link` and dependency resolution read it, so every project that will
be shared or installed should have it. The `dependencies` list is what
`v install` with no arguments installs.

### Module initialization

A module may declare `fn init()`. It runs once when the module is imported,
before `main`:

```v ignore
// db/db.v
module db

fn init() {
    println('db ready')
}

pub fn connect() string {
    return 'connected'
}
```

Keep `init` small. It runs as a side effect of an import, which makes it a poor
place for work the caller might not expect.

## Going deeper

- **One namespace per module.** All files in a directory share it. File order
  does not matter, and a private helper in `calc.v` is callable from
  `extra.v`.
- **The module name must match the directory name.** A directory `calc` whose
  file says `module maths` fails with `bad module definition: main.v imports
  module "calc" but calc/calc.v is defined as module 'maths'`.
- **The search path** is the project folder, `vlib` (the standard library), and
  the global module folders (VMODULES). That is why `import math` finds the
  standard library while `import calc` finds your folder.
- **Compile-time location constants.** `@MOD` is the current module name and
  `@FILE` the current file path:

  ```v
  fn main() {
      println(@MOD)
  }
  ```
```output
main
```

  In a library module `@MOD` prints that module's name; in a program it prints
  `main`.
- **Documentation follows visibility.** `v doc calc` prints the module's
  public API - constants, functions, types and methods that are `pub` - which
  makes it a quick way to review what a module actually exposes.
- **Do not reuse a standard library name.** A local module called `math`
  collides with `vlib/math` at the C level (`conflicting types for 'math__abs'`).
  Pick a project-specific name.

## Common mistakes

| Mistake | What happens | Fix |
|---|---|---|
| `module maths` in a directory called `calc` | `bad module definition: main.v imports module "calc" but calc/calc.v is defined as module 'maths'` | Make the module name equal the directory name |
| `v run main.v` while a helper lives in `util.v` | `unknown function: helper` | Use `v run .` |
| Importing a module and never using it | Warning: `module 'os' is imported but never used` | Remove the import, or write `import os as _` |
| Naming a module after a standard library one | A C-level type conflict at build time | Choose a unique module name |
| Calling `shapes.circle.area()` for `import shapes.circle` | `unknown function` on `shapes` | Call `circle.area()` |
| Forgetting `pub` on the function you import | `function ... is private` | Mark the declaration `pub` |

## Reference

| Form | Meaning |
|---|---|
| `module name` | Declares the module of this file (optional for `main`) |
| `import m` | Import module `m`, call it as `m.fn()` |
| `import m { a, b }` | Import module `m`, bring `a` and `b` into scope |
| `import m as x` | Import module `m`, call it as `x.fn()` |
| `import parent.child` | Import a submodule, call it as `child.fn()` |
| `pub fn f()` | Export a function to other modules |
| `pub const c = 1` | Export a constant |
| `pub struct S {}` | Export a type |
| `fn init()` | Run once when the module is imported |
| `@MOD` / `@FILE` | Current module name / file path |
| `v run .` | Build and run the main module in the current directory |
| `v run file.v` | Build and run one file |
| `v doc m` | Print the public API of module `m` |

## Exercises

1. Create a `greet` module with `pub fn hello(name string) string`, import it
   from `main.v`, and run the project with `v run .`.
2. Split one program into two files in the same module: a private helper in
   `util.v` used by `main.v`. Confirm that `v run main.v` fails and `v run .`
   succeeds.
3. Add a `shapes/circle` submodule and import it as `shapes.circle`. Explain
   why the call is `circle.area(2)` and not `shapes.circle.area(2)`.

## Next

[Visibility](ch07-02-visibility.md)
