# Cross-Compilation and Deployment

A compiled language is worth its keep at the end of the pipeline: one command
produces a binary with no runtime to install. This chapter covers targeting
other operating systems, building a release binary, and packaging what comes
out.

The one idea behind everything here: V generates C for the *target*, and a C
toolchain links it. `-os` and `-arch` choose the target; whether you get an
executable depends on whether a matching linker is available.

## The basics

### Building for the host

Without flags, `v file.v` writes an executable next to the source, and `-o`
says where:

```bash
v main.v               # ./main next to main.v
v -o build/app main.v  # the parent directory is created if needed
v run main.v           # build, run, and delete the binary afterwards
```

`-o build/app` creating `build/` is not a guess: V creates the output path.

### Choosing a target

`-os` selects the operating system and `-arch` the CPU architecture:

```bash
v -os windows -arch amd64 -o app.exe main.v
v -os linux   -arch amd64 -o app-linux main.v
v -os macos   -arch arm64 -o app-macos main.v
```

The continuously tested targets are `windows`, `linux` and `macos`. `v help
build-c` lists the rest - `freebsd`, `openbsd`, `android`, `ios`, `haiku`,
`wasm32` and more - but support for them changes over time, so the help
output of your own `v` is the authority.

V's own releases include native Windows ARM64 binaries, so the compiler runs
natively on that platform too. Cross-compiling *to* an architecture is still
subject to the host toolchain rules below.

What actually happens depends on the host. A program that only uses pure V
needs no target libraries to *generate* code, but the final link still runs a
C compiler for the target. On a Windows host with the default compiler, a
Linux target stops at the link:

```text
linking target linux/amd64 from host windows/amd64 is not supported by the
default C compiler; use -o file.c and compile it with a target toolchain
```

The message is the instruction. Generate C and hand it to a toolchain that
knows the target:

```bash
v -os linux -o app.c main.v
```

On a host with the matching cross compiler installed, the same command can
link directly; `-cc` selects the C compiler, and the
`VCROSS_COMPILER_NAME` environment variable overrides the default cross
compiler for a session (the help notes `x86_64-w64-mingw32-gcc` for Windows
targets and `clang` for Linux targets).

### The `cross` pseudo-target

`-os cross` asks for portable C instead of a binary:

```bash
v -os cross -o app.c main.v
```

The help text is precise about it: V does not resolve a target-dependent
`$if` while generating; it keeps every branch and emits the condition as a C
preprocessor guard. You can see the effect in the generated files - a
`-os linux` build contains only the Linux branch's literals, while a
`-os cross` build contains all of them. The guards have this shape:

```c
#if (defined(__linux__) && !defined(__ANDROID__))
...
#else
...
#endif
```

This is how the bootstrap `vc/v.c` is produced: one C file that any platform's
compiler can finish.

### Platform-specific code

`$if` is compile-time: only the matching branch is emitted for the target.

```v no_run
fn data_dir() string {
	$if windows {
		return 'C:/ProgramData/app'
	} $else $if macos {
		return '/Library/Application Support/app'
	} $else {
		return '/var/lib/app'
	}
}

fn main() {
	println(data_dir())
}
```

The block is `v no_run` because its output differs per platform, but that is
exactly the point: the branch for the wrong platform is never emitted, so a
cross build never has to compile the registry call on Linux or the `epoll`
call on Windows.

## Going deeper

### Production builds

`-prod` enables V's optimizations and turns most warnings into errors:

```bash
v -prod -o app main.v
```

That second half is the useful part in practice: an unused variable that is a
warning in a normal build stops a production build, so `-prod` doubles as a
quality gate. Fix the warning instead of silencing it.

Worth knowing before you rely on it:

- Compile time goes up.
- `-prod` is a build flag, not a run mode: build first, then run the binary.
- TinyCC is not a `-prod` compiler; V stops with `tcc is not allowed with
  -prod`.
- The optimized C still goes through your C compiler. If the toolchain itself
  is misconfigured, the error is a C error, not a V error.

### Build-time configuration

`-d flag=value` defines a compile-time flag, read with `$d('flag', default)`:

```v
fn version() string {
	return $d('version', 'dev')
}

fn main() {
	println('app ${version()}')
}
```
```output
app dev
```

```bash
v -d version=1.4.2 -o app main.v
```

The same mechanism drives `$if`, including flags that only exist in some
builds. The `?` suffix means "may be undefined":

```v
fn main() {
	$if trace ? {
		println('trace on')
	} $else {
		println('trace off')
	}
}
```
```output
trace off
```

Run it plainly and it prints `trace off`; `v -d trace run trace.v` prints
`trace on`. Two predefined flags come from the build mode: `$if prod` is true
in a `-prod` build, and `$if debug` is true in a `-g` build.

### Debug builds and profiles

`-g` keeps debug information and sets `$if debug`, which is the place for
expensive checks:

```v
fn main() {
	$if debug {
		println('checks enabled')
	} $else {
		println('checks disabled')
	}
}
```
```output
checks disabled
```

`v -g` prints `checks enabled`; a plain build prints `checks disabled`. The
same split with `-profile file.txt` records per-function timings - see
[Chapter 22](ch22-performance-and-benchmarking.md).

### Backends

The default backend is `c`. `v help build` lists the others, and their
maturity varies:

- `-b native` compiles to machine code without C. On an amd64 host it is
  limited to Linux/amd64: on Windows it stops with `the amd64 backend currently
  supports only linux/amd64`.
- `-b js` emits JavaScript for a JS runtime such as Node. Check `v help
  build-js` for what your build supports - the backend is experimental and
  not every V construct survives the trip.

For deployment, the safe default remains the C backend: it reaches every
platform V supports, and the binary is a normal native executable.

### Shipping the binary

A release pipeline for a small CLI:

```bash
set -e
v fmt -verify .
v vet .
v -prod -o dist/app-linux-amd64 -os linux -arch amd64 main.v
v -prod -o dist/app-windows-amd64.exe -os windows -arch amd64 main.v
```

`v fmt -verify` fails when a file needs formatting, and `v vet` reports
suspicious constructs - both make good gates. Archive each binary with a
checksum and give the files names a user can install without a README.

A production V binary carries the V runtime inside it; what it still links
against is the operating system's C library. Static linking removes even that
dependency and is a job for the C toolchain, passed through by V:

```bash
v -cflags "-static" -o app main.v
```

`-cflags` and `-ldflags` are passed to the C compiler verbatim. On a musl-based
Linux you can also pin the libc with `-musl`, which is what the `$if musl ?`
branch in library code checks.

### Container images

Since a release binary is self-contained, the runtime stage is trivial. A
multi-stage build keeps the compiler out of the final image:

```dockerfile ignore
FROM vlang/v:latest AS build
WORKDIR /src
COPY . .
RUN v -prod -o /out/server main.v

FROM alpine:3.20
COPY --from=build /out/server /usr/local/bin/server
CMD ["server"]
```

### Embedding assets

A server that needs a CSS file and a favicon is easier to ship when they live
inside the binary. `v bin2v` turns files into V source:

```bash
v bin2v -m main -w assets.v static/style.css static/logo.png
```

The generated file holds each file as a constant:

```v ignore
const style_css = [u8(104), 101, ...]!

fn main() {
	println(style_css.bytestr()) // the original bytes as a string
}
```

`bytestr()` turns the byte array back into a `string`. The generated constants
are private to their module, so generate them into the module that uses them -
usually `main`, as above. The binary then has no working-directory surprises:
the assets are always there.

### Updating the toolchain

`v up` updates the compiler to the latest version from the V repository, and
checks the bundled TinyCC while it is at it:

```bash
v up
```

Run it between releases, not in the middle of one - a new compiler can add
warnings that a `-prod` build turns into errors.

## Common mistakes

| Mistake | What happens | Fix |
|---|---|---|
| Cross-linking to another OS without a target toolchain | `linking target linux/amd64 from host windows/amd64 is not supported by the default C compiler` | `-o app.c` and build with the target toolchain, or build on the target |
| `-os linux -arch arm64` from a Windows host | The bundled sysroot has x86_64 runtime files only | Build for arm64 on the target or in CI |
| Expecting `-os` to run the binary | A cross build produces a file you cannot run on the host | Run it on the target (or an emulator) |
| `-prod` with the default TinyCC | `tcc is not allowed with -prod` | Use gcc or clang |
| Platform-dependent output in a test | The expected output differs per OS | Test per-platform branches with `$if` and assert per branch |
| Committing before formatting | `v fmt -verify` fails the pipeline | Run `v fmt -w .` |

## Reference

| Flag / command | Meaning |
|---|---|
| `-o path` | Output path; parent directories are created |
| `-os <os>` | Target operating system |
| `-os cross` | Portable C, all `$if` branches kept as guards |
| `-arch <arch>` | Target CPU architecture |
| `-cc <compiler>` | C compiler to use |
| `-prod` | Optimized build; most warnings become errors |
| `-g` | Debug build; sets `$if debug` |
| `-d flag[=value]` | Compile-time define, read with `$d` |
| `-gc <mode>` | Garbage collector choice; `-gc none` disables it |
| `-cflags <flag>` | Pass a flag to the C compiler |
| `-ldflags <flag>` | Pass a flag to the linker |
| `-musl` / `-glibc` | Pin the target libc |
| `-b <backend>` | `c` (default), `native`, `js`, ... |
| `v bin2v` | Embed files as V source |
| `v up` | Update the V compiler |
| `v fmt -verify .` / `v vet .` | Formatting and lint gates |

## Exercises

1. Cross-compile a "hello, world" for Windows from your machine, and check
   the binary type with `file app.exe`.
2. Add a `-d version=` define to a program and print it from `$d`.
3. Write a program that prints the OS it was *compiled* for, build it for two
   targets to `.c` output, and find the selected branch in each generated
   file.
