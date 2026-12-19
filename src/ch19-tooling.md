# Chapter 19: Tooling

The `v` command is a toolchain, not just a compiler. This chapter covers the
commands you will actually reach for, what each one does, and what it prints.

## The basics

### v fmt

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

### v vet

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

### v test

Runs the `_test.v` files of a directory or a file:

```bash
v test .
v test mymodule/mymodule_test.v
```

`test_` functions are called automatically, and `assert` inside them records
the failure with its location.

#### Running a specific test

`-run-only` takes a glob pattern, and only the `test_` functions that match run.
A file with no matching function is skipped:

```bash
v test . -run-only test_parse*
v test . -run-only test_foo,test_bar
```

Globs support `*` and `?` - they are not regular expressions. A typo in the
pattern matches nothing, and V still reports success, so check the total.

#### More test options

```bash
v -stats test .             # per-test timing and assertion counts
VTEST_ONLY=strings v test . # only test files whose path contains "strings"
```

### v doc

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

### The debugger

V ships a small debugger. Put `$dbg` where you want to stop, run the program, and a REPL opens with the scope ready:

```v no_run
fn main() {
	for i in 0 .. 3 {
		$dbg
		println(i)
	}
}
```

Commands include `scope`, `p <var>`, `w`/`u` to watch and unwatch, `l` to list source, `bt` for a backtrace, `c` to continue and `q` to quit. For C-level debugging, build with `-g` (V source locations) or `-cg` (C locations) and open the binary in `gdb` or `lldb`.

### Vsh scripts

A `.vsh` file is a V script: it runs without a separate compile step, and `os` is imported for you, so `mkdir()` works unqualified:

```bash
#!/usr/bin/env -S v
mkdir('build')!
execute('ls')
```

`v script.vsh` runs it, and on Unix-like systems `chmod +x` plus the shebang makes it directly executable. The book's own `tools/*.vsh` gates are written this way.

### Watching a program

`v watch run main.v` rebuilds and restarts the program whenever a `.v` file changes. With veb, `v watch -d veb_livereload run .` also refreshes the browser: stylesheet changes apply in place, and page edits keep scroll position, focus and typed form values.

### Dumping an expression

`dump(expr)` prints the source location, the expression and its value, and returns the value, so it can wrap anything:

```v
fn main() {
	x := 21
	println(dump(x * 2))
}
```

It is a quick trace when a debugger is more than the problem needs.

### Graphics tooling: `v shader`

Graphical apps can write shaders in an annotated GLSL dialect and compile them for every target with `v shader <file or project dir>`. `v help` lists it with the other bundled tools.

## Going deeper

### Reading code through the compiler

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

### Coverage

Coverage is a two-step process: compile with `-coverage`, run, then read the
counters.

```bash
v -coverage vcov/ test .    # record what the run entered
v cover vcov/               # a report per file
v cover vcov/ -H            # the hottest lines
v cover vcov/ --uncovered   # functions no run entered
v cover vcov/ --lcov out.info   # the format CI tools read
```

Delete the coverage directory between runs: the counters are appended, so a
stale one reports coverage that no longer exists. `-no-skip-unused` is
sometimes needed so functions only reachable through reflection are compiled
in and counted.

### Shrinking a compiler error

`v reduce` minimises a failing program to the smallest source that still
reproduces the error:

```bash
v reduce -m 'unknown function' bad.v
```

Without `-m`, it only looks for a C compilation error, so a checker error needs
its text passed in. The result lands in `rpdc_<file>.v` in the current folder.
Pair it with `v bug`, which opens a prefilled issue on GitHub, so the report
carries a minimal reproducer instead of the file you happened to be editing.

### Project hygiene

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

### Embedding files

`v bin2v` turns arbitrary files into V constants, so a program can carry its
images and fonts instead of reading them from disk:

```bash
v bin2v -m main -w assets.v logo.png font.ttf
```

The generated file holds `logo_png` and `logo_png_len` (private constants, so
generate it into the module that uses them). Without `-w` the source goes to
stdout. For one file, `$embed_file('logo.png')` does the same at compile time.

### Timing and repeating

```bash
v time CMD              # how long CMD took, and its exit code
v repeat -r 5 "v version"   # repeat and collect statistics
v retry CMD             # rerun until it succeeds (10 retries, 15 minutes)
```

`v time` is the answer when you wonder which of two commands is actually
cheaper. `v repeat` runs a command several times and reports a mean and spread,
with `-w` warmup runs, `-s` series and `-m`/`-f` regression limits for CI.
`v retry` is for flaky network calls or a busy port; `-r` and `-t` change its
limits, and `--` before the command keeps its own flags out of V's parser.

### Talking to coding agents: v mcp

V ships a Model Context Protocol (MCP) server that exposes the compiler itself
as tools. MCP is the protocol coding agents and editors speak; the server is how
an agent asks V a question instead of guessing.

```bash
v mcp tools                     # list the tools, and exit
v mcp serve                     # serve over stdio: what editors launch
v mcp serve --http 127.0.0.1:8080  # serve over Streamable HTTP instead
v mcp serve --read-only         # register no tool that writes a file
v mcp serve --root src          # resolve relative paths against src
```

The tools answer questions only the compiler can answer: what project this is
(`v_project_info`), what a file declares (`v_symbols`), what is at a position
(`v_symbol_at`), where a symbol is used (`v_references`), a stdlib signature
(`v_stdlib_doc`), whether code type-checks (`v_check`), whether the tests pass
(`v_test_run`), a veb app's routes (`v_veb_routes`), plus formatter, rename and
guarded-edit tools (`v_format`, `v_rename_symbol`, `v_edit_replace`).
The parser and formatter run in process, so they answer correctly about code
that does not compile yet; `v_check` runs the compiler, so its answer is the one
a build would give.

Register the server with a client instead of editing its JSON by hand:

```bash
v mcp install                   # show the entry for every client it finds
v mcp install opencode          # write it into opencode's configuration
v mcp install --project         # the project file instead of the user one
v mcp install claude-code --print  # print it, write nothing
v mcp uninstall opencode        # remove it again
v mcp uninstall --all           # remove it from every client that has it
```

The clients it knows:

| Client | User file | Project file | Key |
| --- | --- | --- | --- |
| opencode | `~/.config/opencode/opencode.json` | `opencode.json` | `mcp` |
| Claude Code | `~/.claude.json` | `.mcp.json` | `mcpServers` |
| Cursor | `~/.cursor/mcp.json` | `.cursor/mcp.json` | `mcpServers` |
| VS Code | `<config>/Code/User/mcp.json` | `.vscode/mcp.json` | `servers` |
| Zed | Zed's `settings.json` | - | `context_servers` |
| Gemini CLI | `~/.gemini/settings.json` | `.gemini/settings.json` | `mcpServers` |

An opencode entry, as `v mcp install` writes it, looks like this:

```json
{
  "mcp": {
    "v": {
      "command": ["C:\\Users\\you\\v\\v.exe", "mcp", "serve"],
      "type": "local",
      "enabled": true
    }
  }
}
```

The other clients take a `command` string plus an `args` array instead of one
`command` array. The entry names the compiler that ran the installer, by its
full path, so it keeps working when `PATH` changes. The installer edits the file
textually: comments around the entry survive, other settings are untouched, and
invalid JSON is reported rather than rewritten. It writes no token or
credential - there is nothing to authenticate.

A useful loop once the server is connected:

1. `v_project_info` once, to learn the module, the compiler and the root.
2. `v_symbols` before reading a file; it carries the doc comments.
3. `v_check` after each change; it returns file, line and column.
4. `v_test_run` for behaviour - `v_check` cannot catch a wrong result.

The server also publishes resources: every installed help text is readable as
`v://help/<topic>`, and the bundled skills are readable as
`skill://<name>/<path>`.

### Agent skills: v skills

The compiler also carries agent skills - short instruction sets that an agent
loads when a task matches them. A skill is a directory with a `SKILL.md` entry
point, the layout coding agents already read.

```bash
v skills list                 # the bundled catalogue and what is installed
v skills add v-lang           # install one into this project
v skills add v-tools --global # install one for the current user
v skills update               # refresh stale project skills
v skills update --global      # refresh stale global skills
v skills path v-lang          # where is it installed?
v skills remove v-lang        # uninstall one
```

Project skills live in `.agents/skills/<name>/` and global ones in
`~/.agents/skills/<name>/`. Install only what the work needs: an agent can carry
the names and descriptions in its context and load the full skill on demand.
Installation records what it wrote in `origin.json` beside the skill
directories, which is how `update` tells an unchanged old copy (`stale`) from a
locally edited one (`edited or unrecorded`). `--force` overwrites local edits,
`--dry-run` previews, and `v up -skills` refreshes the global skills while
updating V.

### Agent-friendly compiler output

An agent reading compiler output wants structure, not a source excerpt. Three
flags control that:

```bash
v -check -json-errors main.v    # one JSON object per diagnostic
v -check -agent-errors main.v   # the same, plus an agent envelope
v -nocolor -check main.v        # no ANSI escapes
```

`-json-errors` prints each error, warning and notice as one JSON object per line
on stderr, with `file`, `line`, `col`, `end_line`, `end_col`, `severity` and
`message`. Lines and columns start at 1 and columns count bytes.

`-agent-errors` implies `-json-errors` and adds `error_code` (a stable code such
as `E_CHECK_UNDEFINED_VAR`), `context_snippet` (the offending source line),
`explanation`, `suggested_fix`, `doc_url` and `location`. The codes are
documented in `SKILL.md` at the root of the V repository. `-ai-diagnostics` and
`-agent-diagnostics` are accepted as aliases. `v mcp` requests this form for
`v_check` and `v_test_run` automatically, so an agent using the MCP server gets
it without passing the flag.

For a file containing `x := y + 1` where `y` is undefined, `-agent-errors`
prints this (pretty-printed here; the compiler prints it on one line):

```json
{
  "file": "main.v",
  "line": 2,
  "col": 7,
  "end_line": 2,
  "end_col": 8,
  "severity": "error",
  "message": "undefined variable: `y`",
  "error_code": "E_CHECK_UNDEFINED_VAR",
  "context_snippet": "\tx := y + 1",
  "explanation": "V requires every variable to be declared before it is used. An identifier that resolves to no declaration in scope is an error.",
  "suggested_fix": "Declare the variable before use, for example `name := value`, or fix the typo in its name.",
  "doc_url": "https://github.com/vlang/v/blob/master/SKILL.md#E_CHECK_UNDEFINED_VAR",
  "location": { "file": "main.v", "line": 2, "column": 7 }
}
```

`-color` and `-nocolor` force the ANSI colouring on or off; a log file or a pipe
wants `-nocolor`. `-W` turns warnings into errors, which is what a CI job wants.
Diagnostics go to stderr, so stdout stays clean for the program's own output.

### Checking a build

`-check` is a build flag: it scans, parses and checks every function without
producing a binary.

```bash
v -check .          # the whole project
v -check main.v     # one file
```

It is the fast answer to "does this still compile", and it is what an editor
runs on save. It does not catch errors that only appear during C compilation or
linking - for that you need a real build.

### Cross-compilation

V can compile code for other operating systems and architectures from one
machine:

```bash
v -os windows main.v
v -os linux main.v
v -os macos main.v
v -os linux -arch amd64 main.v
v -os linux -arch arm64 main.v
```

[Cross-Compilation and Deployment](ch21-cross-compilation-and-deployment.md)
covers production builds and the release pipeline.

### Profiling

Profiling is a build flag rather than a command. `-profile` instruments the
program, writes a profile when it exits, and `-prof` is the shorter spelling:

```bash
v -profile profile.txt run main.v   # write the report to profile.txt
v -prof run main.v                  # print the report to standard output
```

The report has five columns: call count, total time, exclusive time, average
time, and the function name. The exclusive time column is what shows where the
program actually spends its time, and it is the one to sort on:

```bash
sort -n -k3 profile.txt | tail
```

Useful companions:

```bash
v -profile-fns println,main -profile run main.v   # only these functions and what they call
v -profile-no-inline -profile profile.txt run main.v   # leave @[inline] out of the report
v -d no_profile_startup -profile - run main.v     # leave module init out of the report
```

For a quick measurement, a stopwatch inside the program is often enough -
[Performance and Benchmarking](ch22-performance-and-benchmarking.md) has the
pattern.

### Diagnosing: v doctor and v env

`v doctor` prints the details a bug report needs: the compiler version, the git
state, the environment, and the C toolchain it found. It also flags a `vlib`
that does not belong to the `v` executable, or a checkout that is not at the
commit V was built from.

```bash
v doctor
```

`v env` prints the settings the compiler uses, one per line, with the value V
would fall back to when a variable is not set - `VEXE`, `VROOT`, `VOS`,
`VARCH`, `VMODULES`, `VTMP`. One name gives just its value, which is what a
shell substitution wants, and `-json` gives all of them as one object:

```bash
v env
v env VMODULES
v env -json
```

### Keeping up: v up and v clean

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

[Chapter 20: Final Project: Web Application](ch20-final-project.md)
