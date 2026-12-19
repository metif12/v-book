# Appendix K: Contributing to V

V is open source, developed in public on GitHub, and written in V itself. A
contribution can be a bug fix in the compiler, a function in a `vlib` module, a
correction in the documentation, or a bug report someone can reproduce. This
appendix is the map; the authoritative guide is `CONTRIBUTING.md` in the
[vlang/v repository](https://github.com/vlang/v/blob/master/CONTRIBUTING.md).

## Ways to help, from easy to advanced

The V project orders its tasks by the time and nerve they take:

1. Read the [language documentation](https://docs.vlang.io) and the
   [module documentation](https://modules.vlang.io). Every unclear sentence is
   a candidate pull request.
2. Write V programs in the areas you care about, and publish them: post them to
   `#showcase-discussion` on [Discord](https://discord.gg/vlang) or add them to
   [awesome-v](https://github.com/vlang/awesome-v).
3. Answer questions in `#help` or `#v-chat` on Discord, or on the
   [discussions page](https://github.com/vlang/v/discussions).
4. Read the new issues in the tracker.
5. Try to reproduce them on your system, and comment with the result.
6. Read pull requests, look for errors, and comment.
7. Send pull requests that fix bugs you confirmed.
8. Suggest new features or tools, then send pull requests that implement them.
9. Work on [V RFCs](https://github.com/vlang/rfcs): review them, give feedback,
   or implement one.

## Reporting a good bug

A bug report is a contribution too. Before opening one:

- Search [the issues](https://github.com/vlang/v/issues) for the same problem.
- Reduce the code to the smallest program that still fails.
- Say what you expected and what happened instead.
- Paste the output of `v version` and `v doctor`, and name your OS.

A short, runnable reproduction gets fixed; a long program that "does not work"
usually waits.

## Setting up the repository

```bash
git clone --depth=1 https://github.com/vlang/v
cd v
make          # or makev.bat on Windows: builds from the committed C bootstrap
./v self      # rebuilds the compiler from V source
```

`v self` is the command you will use most when working on the compiler. Keep a
working `v` binary somewhere before you rebuild: a breaking change can leave you
with a compiler that cannot compile itself. If that happens, `make` recovers
you, because it starts from `vc/v.c`.

Optionally, install the pre-commit hook, which formats your changes before each
commit:

```bash
cp cmd/tools/git_pre_commit_hook.vsh .git/hooks/pre-commit
chmod 755 .git/hooks/pre-commit
```

## Where the compiler lives

The entry point is `cmd/v/v.v` (the command dispatcher), with `vlib/v/v.v` and
`vlib/v/driver/` owning build orchestration. The pipeline is a chain of
directories under `vlib/v/`:

| Stage | Directory | Job |
|---|---|---|
| Scan | `scanner/`, `token/` | Turn source text into tokens |
| Parse | `parser/`, `flat/` | Build the compact syntax tree |
| Check | `types/` | Resolve names, check types, report errors |
| Simplify | `transform/` | Rewrite the checked tree |
| Prune | `markused/` | Remove unreachable declarations |
| Generate | `gen/` | Emit the target language |

`vlib/v/gen/c/` is the main C backend; `gen/` also holds the JavaScript,
WebAssembly and native backends. Everything outside `vlib/v/` is a library
module: `builtin/`, `os/`, `time/`, `net/`, and so on.

## The fork workflow

1. Fork `vlang/v` on GitHub; your copy is `https://github.com/<you>/v`.
2. Clone the main repository and add your fork as a remote:

```bash
git clone --depth=1 https://github.com/vlang/v
cd v
git remote add pullrequest https://github.com/<you>/v
```

3. Create a branch for your change: `git checkout -b fix_something`.
4. Change the code, then format and test it:

```bash
v fmt -w changed_file.v      # V code
v check-md changed_file.md  # Markdown
v test vlib/mymodule        # the tests of one module
v test-all                  # the whole suite, when the change is broad
```

5. Push to your fork: `git push pullrequest`.
6. Open the pull request at <https://github.com/vlang/v/pulls>, and keep pushing
   to the same branch while the review runs.

## Tests come with the fix

V has no formal language specification yet: the compiler's test suite is the
specification. Tests live in `_test.v` files next to the module they test, so a
fix in `vlib/math` comes with a test in `math_test.v`. Run one module's tests
with `v test vlib/math`; `TESTS.md` in the repository explains `v test-all` and
the CI jobs.

A pull request that fixes a bug should contain the test that failed before the
fix. It is also the quickest way to show a reviewer what the bug was.

## Debugging the compiler

```bash
./v -v file.v                 # verbose stage output
./v -show-timings file.v      # stage timings and memory, without the verbose log
./v -showcc -keepc -cg file.v # show the C compiler call, keep the C, add C locations
./v -printfn main__main -o file.c file.v  # write the generated C
```

`-cg` puts C source locations in the binary for a debugger; use `-g` for V
source locations instead. On macOS, `-show-instructions` also reports retired
CPU instructions per stage.

## Documentation and this book

The language reference is `doc/docs.md`. Module docs are generated from the
`//` comments above declarations, so a clear doc comment is a contribution too;
`v doc <module>` renders one locally. The translations of this book have their
own workflow in
[translations/README.md](https://github.com/metif12/v-book/blob/main/translations/README.md).

## Community

- Discord: <https://discord.gg/vlang> - `#help`, `#v-chat`, `#showcase-discussion`
- GitHub Discussions: <https://github.com/vlang/v/discussions>
- V RFCs: <https://github.com/vlang/rfcs>

Be respectful and constructive in issues, pull requests and chat.

## Checklist

| Before you send a pull request | Command |
|---|---|
| Format V code | `v fmt -w <files>` |
| Check Markdown | `v check-md <files>` |
| Run the module tests | `v test vlib/<module>` |
| Rebuild the compiler | `v self` |
| Write the description | what changed, why, and which issue it closes |
