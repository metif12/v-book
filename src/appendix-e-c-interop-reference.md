# Appendix E: V and C Interop Reference

V compiles through C, so talking to C is direct: include the header, declare
the function, and V generates the call. This appendix is the quick reference;
the guided tour is [Chapter 16: C Interop](ch16-c-interop.md).

A convention worth following from day one: keep `C.` calls in files named
`foo.c.v` (and `JS.` calls in `foo.js.v`). Then the compiler knows which code
is backend-specific, and `-Wimpure-v` can flag an interop call that escaped
into ordinary code.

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

[Appendix F: Translations](appendix-f-translations.md)
