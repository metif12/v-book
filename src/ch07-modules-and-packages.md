# Chapter 7: Modules and Packages

Programs grow by being split. V does that with modules: a module is a directory
of `.v` files with one shared namespace, and `import` is the only way one module
reaches another. This chapter covers the layout rules, what a module exposes to
its importers, and how packages travel between machines with VPM.

## The basics

A module is a folder. `main.v` at the project root is the `main` module, and
each subfolder can be a module of its own:

```
my_project/
├── v.mod
├── main.v
└── math/
    └── math.v
```

```v ignore
// math/math.v
module math

pub fn add(a int, b int) int {
    return a + b
}
```

```v ignore
// main.v
import math

fn main() {
    println(math.add(2, 3))
}
```

The import name is the folder name, and `pub` is what makes `add` callable from
outside. Everything without `pub` stays inside the module.

The same mechanism reaches the standard library:

```v
import math

fn main() {
    println(math.sqrt(144))
    println(math.min(3, 5))
}
```
```output
12.0
3
```

Modules can also come from VPM, V's package registry. `v install` puts a
package into the global module folder and the import looks identical:

```bash
v install PACKAGE
```

## The three pieces

| Page | Question it answers |
|---|---|
| [Module System](ch07-01-module-system.md) | How are files and folders organized into modules, and how does `import` resolve? |
| [Visibility](ch07-02-visibility.md) | What can another module see and use? |
| [VPM](ch07-03-vpm.md) | How are packages installed, linked, updated and removed? |

## Going deeper

- **A module is a namespace, not a file.** Every `.v` file in a directory
  shares the namespace, so splitting a module into several files changes
  nothing for importers.
- **Import is per file.** Two files in the same module each need their own
  `import` before they can use another module.
- **The default is private.** Functions, constants, types and fields are
  hidden until marked `pub`, and a struct's fields have their own visibility
  separate from the struct's.
- **Packages are modules.** VPM does not introduce a second kind of
  dependency; it just puts modules where the import search path can find them.
- **`v.mod` describes the project.** It names the project and lists its
  dependencies; `v.mod.lock` records the exact resolved versions.

## Common mistakes

| Mistake | What happens | Fix |
|---|---|---|
| Folder and `module` declaration disagree | `bad module definition` | Make the names match |
| `v run main.v` with helpers in another file | `unknown function` | `v run .` |
| Forgetting `pub` | `function ... is private` | Export it |
| Importing an uninstalled package | `cannot import module ... (not found)` | `v install PACKAGE` |
| Reusing a standard library module name | A C-level type conflict | Pick a unique name |

## Reference

| Command | Purpose |
|---|---|
| `v run .` | Build and run the current module |
| `v run file.v` | Build and run one file |
| `v doc MODULE` | Print a module's public API |
| `v install PACKAGE` | Install a package |
| `v search TERM` | Search VPM |
| `v mod why MODULE` | Show the import chain for a module |

## Exercises

1. Split a small program into `main.v` plus a `tools/` module with one public
   function and one private helper.
2. Mark a struct `pub` but leave its fields private. From another module, try
   to read a field and then add a public method that does it for you.
3. Install a package from VPM and import it. Then run `v list` and `v why` to
   see how the project knows about it.

## Next

[Chapter 8: Collections](ch08-collections.md)
