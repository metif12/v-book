# Debugging and Scripts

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

## Vsh scripts

A `.vsh` file is a V script: it runs without a separate compile step, and `os` is imported for you, so `mkdir()` works unqualified:

```bash
#!/usr/bin/env -S v
mkdir('build')!
execute('ls')
```

`v script.vsh` runs it, and on Unix-like systems `chmod +x` plus the shebang makes it directly executable. The book's own `tools/*.vsh` gates are written this way.

## Watching a program

`v watch run main.v` rebuilds and restarts the program whenever a `.v` file changes. With veb, `v watch -d veb_livereload run .` also refreshes the browser: stylesheet changes apply in place, and page edits keep scroll position, focus and typed form values.
## Coverage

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

## Shrinking a compiler error

`v reduce` minimises a failing program to the smallest source that still
reproduces the error:

```bash
v reduce -m 'unknown function' bad.v
```

Without `-m`, it only looks for a C compilation error, so a checker error needs
its text passed in. The result lands in `rpdc_<file>.v` in the current folder.
Pair it with `v bug`, which opens a prefilled issue on GitHub, so the report
carries a minimal reproducer instead of the file you happened to be editing.

## Timing and repeating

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

## Profiling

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
[Performance and Benchmarking](ch19-performance-and-benchmarking.md) has the
pattern.

## Diagnosing: v doctor and v env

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

