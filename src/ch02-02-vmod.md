# v.mod

Every V project can carry a `v.mod` at its root: a manifest that names the
project and records what it depends on. The compiler and VPM read it - you
write it.

## A minimal file

```v ignore
Module {
    name: 'my_project'
    description: 'My first V project'
    version: '0.1.0'
    license: 'MIT'
    dependencies: []
}
```

It is ordinary V syntax - a `Module` struct literal with single-quoted strings.

## Fields

| Field | Meaning |
|---|---|
| `name` | The project's module name, e.g. `v_book` |
| `description` | One line about the project |
| `version` | Semantic version of your project |
| `license` | License identifier |
| `dependencies` | VPM packages this project imports |

The name is the project's own identity: it does not have to match the folder
name exactly (this book lives in `v-book/` and is named `v_book`).

## Dependencies

Dependencies are listed by hand in `dependencies`. When compiling, V resolves
imports against three places, in order: the project folder, `vlib`, and the
global module folders. Nothing records which of those a build actually uses, so
a dependency can stay in `v.mod` long after the code stopped importing it.

VPM manages the installed modules:

| Command | Does |
|---|---|
| `v install <pkg>` | Install a module from VPM |
| `v remove <pkg>` | Remove an installed module |
| `v search <term>` | Search VPM |
| `v update <pkg>` | Update an installed module |
| `v list` | List installed modules |

The project's own dependency questions are answered by:

| Command | Does |
|---|---|
| `v mod why <module>` | Print the chain of imports that brings a module into the build |
| `v mod graph` | Show the dependency graph |

## Is it required?

A single-file program (`v run main.v`) needs none. A project with imports and
external packages benefits from one: VPM and the tooling use it to know what
your project is and what it needs.

## Going deeper

- `v.mod` is V code, so a syntax error in it reads like a syntax error in a program.
- The compiler searches the project folder first - a local module shadows an installed package with the same name.
- Keep `dependencies` honest: run `v mod why` before deleting an entry you think is unused.

## Common mistakes

| Mistake | What happens | Fix |
|---|---|---|
| Forgetting a dependency | Import error while compiling | Add it to `dependencies` and install it |
| Leaving a stale dependency | `v mod why` shows nothing uses it | Remove the entry |
| Double quotes in the file | It is V syntax - single quotes are the style | Use `'name'` |

## Exercises

1. Add a package you find with `v search` to a scratch project and inspect the result with `v mod graph`.
2. Run `v mod why` for a module this book imports and read the chain.

## Next

[Formatting with v fmt](ch02-03-formatting.md)
