# VPM

VPM is V's package registry, and the tools that talk to it ship with the
compiler. There is nothing else to install: `v install`, `v search`, `v update`
and the rest are subcommands of `v`. A package is just a module, so using one
looks exactly like importing a standard library module.

## The basics

### Installing

```bash
v install PACKAGE
```

The package is downloaded into VMODULES - the global module folder. Run
`v env` to see exactly where that is; on Windows it is under your user profile
(`...\.vmodules`), and the `VMODULES` environment variable overrides it.

After installing, import the module by name:

```v ignore
import mypackage

fn main() {
    println(mypackage.hello())
}
```

No path appears in the source. V resolves the name through the module search
path: the project folder first, then `vlib`, then VMODULES.

### Searching

```bash
v search json
```

`v search` queries the registry and prints matching packages. The catalogue
changes constantly, so search before installing instead of trusting a name you
remember.

### Managing what is installed

```bash
v list                 # everything installed
v outdated             # installed modules that have newer versions
v show PACKAGE         # details of a package on VPM
v update PACKAGE       # update one
v update               # update all
v upgrade              # upgrade all outdated modules
v remove PACKAGE       # uninstall one
```

`v update` and `v remove` also rewrite the project's `v.mod.lock` when they are
run inside a project, so the lock file stays consistent with what is installed.

### Dependencies in v.mod

A project records what it needs in `v.mod`:

```v ignore
Module {
    name: 'my_project'
    description: 'My first V project'
    version: '0.1.0'
    license: 'MIT'
    dependencies: []
}
```

With packages listed there, `v install` with no arguments installs all of them:

```bash
v install
```

A dependency string can be a version or a range, and the manifest can say more
than what to install:

```v ignore
Module {
    dependencies: ['vsl@^0.1.47', 'nedpals.args@>=0.4.0 <0.6.0']
    dev_dependencies: ['markdown'] // needed by this project, not by its users
    min_v: '0.5.3'                 // refuse to resolve on an older V
}
```

VPM picks a tagged release that satisfies every requirement, and backtracks to
older releases when they conflict. `dependency_overrides` in the root manifest
can force one package's version across the whole graph.

Resolved commits are recorded in `v.mod.lock`, next to `v.mod`. Commit the lock
file when you want every checkout of the project to build with the same
dependency versions.

### Locking dependency revisions

Inside a project with a `v.mod`, `v install` records what it resolved in `v.mod.lock`. Commit that file so every machine and CI job builds the same revisions.

```bash
v install               # resolve the dependencies and write v.mod.lock
v install --locked      # fail instead of resolving anything anew (CI)
v update mypackage      # move one dependency to its latest revision
```

Each entry records the requested version, the resolved tag or pseudo-version, the full revision SHA and the source URL.

### Publishing a package

A package is a folder with a `v.mod` and a `module` line in its sources:

```bash
v new mypackage
cd mypackage
git init
git add .
git commit -m INIT
```

Push it to a public GitHub repository, then register it at <https://vpm.vlang.io/new> (log in with GitHub). The published name is `<github-user>.<package>`, so `v install myuser.mypackage` works anywhere. Check the name and URL twice: the entry cannot be edited after submission.

## Going deeper

### Local installs

`v install --local` puts the package into the project's own module folder - the
one holding `v.mod` - instead of VMODULES:

```bash
v install --local PACKAGE
```

That keeps a project self-contained and makes the dependency part of the
checkout. `--locked` refuses to resolve a dependency differently from
`v.mod.lock`, which is what CI usually wants.

Ranged projects have more precise updates: `v update -p PACKAGE --precise REF`
selects one exact ref while checking every constraint, and `v update --latest`
widens direct requirements to caret ranges for the newest resolvable stable
release. `v install --frozen` uses the lock file without writing it. To see
*why* a version was chosen, `v why PACKAGE` shows each parent's constraint and
`v mod graph` prints the dependency edges with their versions.

### Linking a module you are developing

A module you are editing is not installed - it is linked. `v link` symlinks the
current project into VMODULES, using the `name` field of its `v.mod`:

```bash
cd mymodule
v link
# now other projects can `import mymodule`
v unlink
```

This is the workflow for developing a library and a consumer at the same time:
edit the library, run the consumer, see the change immediately.

### Why is this module here?

Two commands answer similar questions from different sources:

```bash
v mod why mymodule    # the import chain that brings it into the build
v mod graph           # dependency edges declared in v.mod
v why                 # the v.mod dependency graph
```

`v mod why` reads the actual `import` statements, so it explains the build.
`v why` reads `v.mod` manifests, never touches the network, and explains the
declared dependencies - including ones nothing imports any more.

### Version ranges and other sources

```bash
v install vsl@^0.1.47            # a version range
v install --git https://example.com/foo.git
v install --once PACKAGE        # only if not already installed
```

Ranges select tags that satisfy every requirement, backtracking across releases
when needed. A failed resolution prints the requirement chains before changing
anything installed.

### Running tools

A package can be a program rather than a library:

```bash
v tool            # list the tool modules that can be seen
v tool greet      # build and run the module named greet
```

`v tool NAME` resolves the name the way an import would, so the same lookup
rules apply. It builds and runs code from the module search path - the same
trust you already place in a package when you install it.

## Common mistakes

| Mistake | What happens | Fix |
|---|---|---|
| Importing a module that is not installed | `cannot import module "nosuchmodule" (not found)` | `v install PACKAGE` |
| Editing files in VMODULES directly | Your changes disappear on the next update and are not in version control | Develop in a folder and `v link` it |
| Forgetting to list a dependency in `v.mod` | Another machine cannot reproduce the build | Add it to `dependencies` and commit `v.mod.lock` |
| Expecting `v why` to read imports | It only reads `v.mod` manifests | Use `v mod why` |
| Running `v update` inside a project and ignoring the lock diff | `v.mod.lock` changes with the update | Review and commit the lock change |
| Assuming a package name is free | The registry changes; a name may be taken | `v search` first |

## Reference

| Command | Purpose |
|---|---|
| `v install PACKAGE` | Install one package into VMODULES |
| `v install` | Install everything in `v.mod` |
| `v install --local PACKAGE` | Install into the project folder |
| `v search TERM` | Search VPM |
| `v list` | List installed packages |
| `v outdated` | List packages with updates |
| `v show PACKAGE` | Show a package's details |
| `v update [PACKAGE]` | Update one or all |
| `v upgrade` | Upgrade all outdated modules |
| `v remove [PACKAGE]` | Remove one or all |
| `v link` / `v unlink` | Add / remove the current project in VMODULES |
| `v mod why MODULE` | Show the import chain for a module |
| `v why` | Show the `v.mod` dependency graph |
| `v tool [NAME]` | List or run tool modules |
| `v env` | Print VMODULES, VROOT and related paths |

## Exercises

1. Run `v search` for a topic you care about, install a package, and import it
   in a throwaway project.
2. Add a dependency to `v.mod`, then run bare `v install` and check that
   `v.mod.lock` appears.
3. Create a small module, `v link` it into VMODULES, use it from a second
   project, then `v unlink` it and observe the import fail.

## Next

[Chapter 8: Collections](ch08-collections.md)
