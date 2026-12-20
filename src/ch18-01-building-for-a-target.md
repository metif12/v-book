# Building for a Target

Without flags, `v file.v` writes an executable next to the source, and `-o`
says where:

```bash
v main.v               # ./main next to main.v
v -o build/app main.v  # the parent directory is created if needed
v run main.v           # build, run, and delete the binary afterwards
```

`-o build/app` creating `build/` is not a guess: V creates the output path.

## Choosing a target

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
