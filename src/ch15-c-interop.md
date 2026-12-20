# Chapter 15: C Interop

V compiles to C, and that makes C interop unusually direct: you include a C
header, redeclare the functions you need on the V side, and call them. The same
door swings both ways - a V function marked `@[export]` can be linked from C.
This chapter covers calling C, being called from C, and the type and memory
rules that decide whether the boundary is safe.

Keep `C.` calls in files named `foo.c.v` when you can: the suffix tells the
compiler (and readers) that the file is backend-specific, and lets
`-Wimpure-v` flag interop that escaped into ordinary code.


## In this chapter

- [Calling C](ch15-01-calling-c.md)
- [Callbacks](ch15-02-callbacks.md)
- [Calling V from C](ch15-03-calling-v-from-c.md)
- [Inline Assembly](ch15-04-inline-assembly.md)

## Going deeper

### C structs

A C struct is redeclared as `struct C.Name`. You only need the fields you use,
but their types and order must match the C definition. C `int` is 32 bits, so
the field type is `i32` - V's own `int` is 64 bits on a 64-bit target:

```v
#include <time.h>

struct C.tm {
	tm_sec  i32
	tm_min  i32
	tm_hour i32
	tm_mday i32
	tm_mon  i32
	tm_year i32
}

fn C.gmtime(&i64) &C.tm

fn main() {
	t := i64(0)
	tm := C.gmtime(&t)
	println('${tm.tm_year + 1900}-${tm.tm_mon + 1}-${tm.tm_mday}')
}
```
```output
1970-1-1
```

The epoch is a fixed timestamp, so the output does not depend on today's date.
`C.gmtime` returns a pointer, and V dereferences the fields automatically.

When the C type is a typedef of an anonymous struct, add `@[typedef]`. An opaque
handle such as `FILE` needs only the name - no fields - because the pointer is
all V ever touches:

```v ignore
#include <stdio.h>

@[typedef]
struct C.FILE {}

fn C.fopen(const_filename &char, const_mode &char) &C.FILE
fn C.fclose(stream &C.FILE) int
```

### Directives and flags

| Directive | Effect |
|---|---|
| `#include "file.h"` | Paste a header into the generated C |
| `#include <file.h>` | Same, for system headers |
| `#flag -lm` | Pass a flag to the C compiler/linker |
| `#flag -I/path` | Add an include directory |
| `#flag -L/path` | Add a library directory |
| `#flag linux -lm` | Apply the flag only when targeting Linux |

Each flag goes on its own line. `#include` only affects the C side: V still
needs the `fn C.` declarations for everything you call.

### Types across the boundary

| C | V |
|---|---|
| `int` (struct field) | `i32` |
| `int` (function signature) | `int` |
| `unsigned` / `size_t` | `uint` |
| `float` / `double` | `f32` / `f64` |
| `char*` | `charptr` or `&char` |
| `const char*` | `const_name &char` |
| `void*` | `voidptr` |
| `T*` | `&T` |
| function pointer | `fn (...) ...` |

`C.int` is not a type you can use in V expressions - `C.int(42)` is an error
about an unknown C function. Use V's own types; the mapping above is what the C
side will see.

### `unsafe` and memory

Pointer casts and reading through a C pointer need `unsafe`:

```v ignore
raw := voidptr(0)
ip := unsafe { &int(raw) }   // treat a voidptr as &int
val := unsafe { *ip }        // read through it
```

The rules that keep this sound:

- A pointer passed to C must stay valid for as long as C uses it. Do not let
  the owning V value go out of scope, and do not let the GC move it.
- A C pointer stored in V must not outlive the C object it points into.
- Keep each `unsafe` block small and comment why the cast is valid.

### Translating C to V

`v translate` converts C source to V:

```bash
v translate myheader.h
```

It relies on the external C2V tool, which V downloads into `~/.vmodules/c2v`
on first use. The result is a starting point: translated code often needs
cleanup, and V-specific types (`string` instead of `char*`) have to be adopted
by hand.

## Common mistakes

| Mistake | What happens | Fix |
|---|---|---|
| `C.int(42)` | Compile error: unknown C function | Use `i32(42)` or `int(42)` |
| `c'hello ${name}'` | The text is taken literally | Build a V string, pass `.str` |
| No `fn C.` declaration | Compile error: unknown function | Declare the C function with V types |
| Missing `#include` | A C compiler error, not a V error | Add the header |
| Missing `-lm` on Linux | Linker error for `sqrt`, `sin`, ... | `#flag linux -lm` |
| `int` field in a redeclared C struct | Wrong size and layout on 64-bit | Use `i32` |
| Reading a C pointer after its owner died | Undefined behaviour | Keep the owner alive |
| `cstring_to_vstring(p)` outside `unsafe` | Compiler warning about an unsafe call | Wrap it in `unsafe { }` |

## Reference

| Form | Meaning |
|---|---|
| `#include <x.h>` | Include a C header |
| `#flag -lm` | Pass a compiler/linker flag |
| `fn C.name(args) ret` | Declare a C function |
| `c'text'` | C string literal (no interpolation) |
| `s.str` | The `char*` behind a V string |
| `unsafe { cstring_to_vstring(p) }` | Copy a C string into a V string |
| `struct C.Name { ... }` | Redeclare a C struct |
| `@[typedef] struct C.Name {}` | Redeclare a typedef'd C struct |
| `@[export: 'name']` | Export a V function to C |
| `voidptr` / `byteptr` / `charptr` | Untyped / byte / text pointers |
| `v -shared -o lib.so file.v` | Build a shared library |
| `v -o out.c file.v` | Emit C instead of compiling |
| `v translate file.c` | Translate C to V (needs C2V) |

## Exercises

1. Declare and call C's `abs` from `<stdlib.h>` for an `int`, then C's `fabs` from `<math.h>` for an `f64`.
2. Write a V function `fn clamp(x int, lo int, hi int) int`, export it as `v_clamp`, and build it as a shared library. Check the symbol with `objdump -p lib.dll | findstr v_clamp` (or `nm` on Unix).
3. Sort an array of strings in C with `qsort` and a V callback. Hint: the elements are `&char` pointers, and the callback compares two `&&char` values with `C.strcmp`.

## Including headers and passing flags

```v ignore
#include "myheader.h"
#flag -lm
#flag -I/path/to/include
#flag -L/path/to/lib
```

`#include` pastes the C header into the generated C. `#flag` passes one flag to
the C compiler for this module - libraries (`-l`), include paths (`-I`) and
library paths (`-L`).

## Declaring C functions

A C function is declared like a V function with `C.` in its name and no body:

```v ignore
fn C.my_c_function(int) int
fn C.sqrt(f64) f64
```

Here is one that runs:

```v
#flag -lm
#include "math.h"

fn C.sqrt(f64) f64

fn main() {
    println(C.sqrt(16.0))
}
```
```output
4.0
```

## Types across the boundary

| C | V |
|---|---|
| `int` | `int` |
| `float` | `f32` |
| `double` | `f64` |
| `void*` | `voidptr` |
| `T*` | `&T` |

C string literals are written `c'text'`.

## Exporting V functions to C

```v ignore
@[export: 'my_v_function']
fn my_v_function(x int) int {
	return x * 2
}
```

The C side sees a function named `my_v_function`.

## Memory rules

- A V pointer handed to C must not be freed or moved while C holds it.
- C must not keep the pointer after the V object goes out of scope.
- Keep each `unsafe` block as small as possible, with a comment saying why it
  is sound.

## Building

```bash
v main.v                      # default C backend
v -cc gcc main.v              # choose the C compiler
v -cflags "-O2" main.v        # extra C compiler flags
v -shared -o libmylib.so mylib.v   # build a shared library
```

## #pkgconfig

`#pkgconfig` asks `pkg-config` for a C library's compile and link flags:

```v ignore
#pkgconfig sqlite3
#pkgconfig --cflags --libs sqlite3 // the same, spelled out
```

`pkg-config` must be installed and the package must resolve; otherwise the directive silently contributes nothing and the build fails later on a missing header or symbol. Guard it with the compile-time probe `$if $pkgconfig('sqlite3') { ... }` and give fallback `#flag`s in the `$else` branch, as `vlib/db/sqlite` does. Extra `.pc` paths come from `PKG_CONFIG_PATH`.

## Reference

| Form | Meaning |
|---|---|
| `#include "x.h"` | Include a C header |
| `#flag -lm` | Pass a flag to the C compiler |
| `fn C.f(int) int` | Declare a C function |
| `c'text'` | C string literal |
| `@[export: 'name']` | Export a V function under a C name |
| `voidptr` | Untyped C pointer |
| `unsafe { ... }` | Pointer work the compiler cannot check |

## Next

[Chapter 16: Testing](ch16-testing.md)
