# Chapter 17: Tooling

The `v` command is a toolchain, not just a compiler. This chapter covers the
commands you will actually reach for, what each one does, and what it prints.


## In this chapter

- [Everyday Commands](ch17-01-everyday-commands.md)
- [Debugging and Scripts](ch17-02-debugging-and-scripts.md)
- [Dumping an Expression](ch17-03-dumping-an-expression.md)
- [GPU Shaders](ch17-04-gpu-shaders.md)
- [Working with Coding Agents](ch17-05-working-with-coding-agents.md)

## Packages and tools

Modules are installed from [VPM](https://vpm.url4e.com) into `~/.vmodules`:

```bash
v install mymodule
v install --local mymodule              # into the project instead
v list                                  # what is installed
v outdated                              # what has an update
v update mymodule                       # update one
v upgrade                               # update everything
v remove mymodule                       # uninstall
v search mymodule                       # search the registry
v show mymodule                         # details of a published module
v mod why mymodule                      # why a module is in the build graph
```

Dependencies resolved for a project are recorded in `v.mod.lock`, and
`v install --locked` refuses to resolve them differently.

`v link` symlinks the current project into `~/.vmodules`, which is how you
develop a module and use it at the same time. `v unlink` undoes it.

`v tool NAME` builds and runs a tool module by name, the way an import would
resolve it - no path to remember:

```bash
v tool greet        # run ~/.vmodules/greet, or a checkout beside the project
v tool              # list the tool modules V can see
```

## Common mistakes

| Mistake | What happens | Fix |
|---|---|---|
| Running `v fmt` and expecting the file to change | The formatted source is printed | Use `v fmt -w` |
| Using `v fmt -c` as the only CI gate | It is quicker but less precise than `-verify` | Use `-verify` in CI |
| A typo in `-run-only` | Nothing matches, and V reports success with 0 tests | Check the pattern and the total |
| Expecting `v -check` to catch C errors | Only V code is parsed and checked | Do a real build too |
| `v up` inside a CI pipeline | It changes the compiler under the build | Pin a version |
| Reading `v doctor` as optional in a bug report | It carries the vlib/compiler mismatch warnings | Paste it whole |
| Running `v watch` in a script | It keeps running and re-runs on every change | Run it in a terminal |
| Reusing a coverage directory | Counters are appended, so the report is stale | Delete it between runs |
| Parsing colour-coded diagnostics in a script | ANSI escapes pollute the text | `-nocolor`, or `-json-errors` for structure |
| Expecting `v mcp install` to need a token | The entry names the compiler, nothing else | Nothing to configure |

## Reference

| Command | What it answers |
|---|---|
| `v fmt` | Is the source formatted? (`-w`, `-diff`, `-l`, `-verify`, `-c`) |
| `v vet` | Does anything look suspicious? (`-W`, `-F`, `-I`, `-r`, `-p`) |
| `v test` | Do the tests pass? (`-run-only`, `-stats`, `VTEST_ONLY`) |
| `v doc` | What does this module document? (`-all`, `-f`, `-o`, `-os cross`) |
| `v ast` | What is the shape of this file? (`-p` for JSON on stdout) |
| `v where` | Where is this symbol declared? (`-mod`, `-dir`, `-vis`) |
| `v mod why` | What imports this module? |
| `v reduce` | What is the smallest source that still fails? |
| `v cover` | What did the test run execute? (`-H`, `--uncovered`, `--lcov`) |
| `v missdoc` | Which public functions lack a doc comment? (`-p`, `--verify`) |
| `v check-md` | Do the V blocks in this Markdown compile? |
| `v bump` | Move the version in `v.mod` forward (`--patch`, `--minor`, `--major`) |
| `v bin2v` | Embed these files as V constants |
| `v time`, `v repeat`, `v retry` | How long does it take, and is it flaky? |
| `v mcp` | How does a coding agent talk to this compiler? (`serve`, `tools`, `install`) |
| `v skills` | Which agent skills does this compiler ship? (`list`, `add`, `update`, `remove`, `path`) |
| `v -check` | Does the V code still compile? |
| `v -json-errors`, `v -agent-errors` | Can a tool read the diagnostics as JSON? (the agent form implies the JSON one) |
| `v -color`, `v -nocolor` | Should diagnostics keep ANSI colours? |
| `v -profile` | Where does the program spend its time? |
| `v doctor`, `v env` | What is this installation doing? |
| `v up`, `v clean` | Update the compiler, remove build leftovers |
| `v install`, `v list`, `v outdated`, `v update`, `v upgrade`, `v remove` | Package management |
| `v link`, `v unlink` | Use a local checkout as an installed module |
| `v tool` | Run a tool module by name |

## Exercises

1. Run `v fmt -l .` in a project, format one listed file with `-w`, and confirm it disappears from the list.
2. Add two `test_` functions, make one fail, and run only the other with `-run-only`.
3. Compile a tiny program with `-profile profile.txt`, then sort the report by exclusive time and name the slowest function.

## Next

[Chapter 18: Cross-Compilation and Deployment](ch18-cross-compilation-and-deployment.md)
