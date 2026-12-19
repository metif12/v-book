# Chapter 16: C Interop

V compiles to C, and that makes C interop unusually direct: you include a C
header, redeclare the functions you need on the V side, and call them. The same
door swings both ways - a V function marked `@[export]` can be linked from C.
This chapter covers calling C, being called from C, and the type and memory
rules that decide whether the boundary is safe.

Keep `C.` calls in files named `foo.c.v` when you can: the suffix tells the
compiler (and readers) that the file is backend-specific, and lets
`-Wimpure-v` flag interop that escaped into ordinary code.

## The basics

### Calling a C function

```v
#flag linux -lm
#include <math.h>

fn C.sqrt(f64) f64

fn main() {
	println(C.sqrt(16.0))
}
```
```output
4.0
```

Three lines do the work:

- `#include <math.h>` is pasted into the generated C, so the C compiler sees
  the real declaration.
- `fn C.sqrt(f64) f64` redeclares just the function you call, with V types. V
  does not parse the header, so it knows nothing about `sqrt` until you write
  this line. It needs no body - the implementation lives in the C library.
- `#flag linux -lm` passes `-lm` to the C linker on Linux only, where `sqrt`
  lives in the math library. On Windows the line is ignored and the program
  still builds.

Parameter names are optional in a `C.` declaration; only the types matter.

### C string literals

C functions that take text usually take a `char*`. In V, write a C string
literal with `c'...'` - it is a zero-terminated C string, not a V string:

```v
#include <stdio.h>

fn C.puts(byteptr) int

fn main() {
	C.puts(c'Hello, World!')
}
```
```output
Hello, World!
```

`byteptr` is a pointer to raw bytes - the type `puts` accepts for its C
string argument. `c'...'` does **not** interpolate, unlike ordinary V
strings:

```v
#include <stdio.h>

fn C.puts(byteptr) int

fn main() {
	name := 'V'
	println(name)
	C.puts(c'hello ${name}')
}
```
```output
V
hello ${name}
```

It prints the literal text `hello ${name}`. Build the string on the V side
first, then pass its C representation.

### Passing V strings to C

A V string is zero-terminated, and its `str` field is the underlying `char*`.
Declare the parameter as `charptr` (or `&char`) and pass `s.str`:

```v
#include <string.h>

fn C.strlen(charptr) uint

fn main() {
	s := 'hello'
	println(s.len)
	println(C.strlen(charptr(s.str)))
	println(C.strlen(c'world'))
}
```
```output
5
5
5
```

`uint` matches C's `size_t` for the return value. The V string must stay alive
while C uses the pointer - which is guaranteed here, because the call returns
before `s` goes out of scope.

Coming back the other way, `cstring_to_vstring` copies a C string into a V
string. It is unsafe because V cannot check that the pointer is valid or
terminated:

```v
#include <stdlib.h>

fn C.getenv(&char) &char

fn main() {
	p := C.getenv(c'PATH')
	if p == unsafe { nil } {
		println('PATH is not set')
		return
	}
	s := unsafe { cstring_to_vstring(p) }
	println(s.len > 0)
}
```
```output
true
```

### Variadic C functions

`printf` and its family take a format plus a variable number of arguments. V
declares those as `...voidptr`, and the format parameter as `const_format &char`
so the `const` is not lost:

```v
#include <stdio.h>

fn C.printf(const_format &char, ...voidptr) int

fn main() {
	name := 'V'
	C.printf(c'hello %s\n', name.str)
	C.printf(c'number %d\n', 42)
}
```
```output
hello V
number 42
```

Pass `name.str` for a V string and the value itself for numbers. The C compiler
cannot check the format against the arguments - a wrong `%` specifier is
undefined behaviour, not a V error.

### Callbacks

A C function that takes a function pointer accepts a V function with a matching
signature. `atexit` is the smallest example:

```v
#include <stdio.h>
#include <stdlib.h>

fn C.atexit(fn ())

fn goodbye() {
	println('goodbye from V')
}

fn main() {
	C.atexit(goodbye)
	println('main ends')
}
```
```output
main ends
goodbye from V
```

The more interesting case is `qsort`, where C calls your comparison function
many times:

```v
#include <stdlib.h>

fn C.qsort(base voidptr, nmemb uint, size uint, compar fn (const_a voidptr, const_b voidptr) int)

fn compare(a voidptr, b voidptr) int {
	va := unsafe { &int(a) }
	vb := unsafe { &int(b) }
	return *va - *vb
}

fn main() {
	mut nums := [3, 1, 2]
	C.qsort(nums.data, nums.len, sizeof(int), compare)
	println(nums)
}
```
```output
[1, 2, 3]
```

The callback receives untyped pointers, so it casts them back to `&int` inside
`unsafe`. `nums.data` is the array's buffer, `nums.len` its length, and
`sizeof(int)` the element size - all three are what `qsort` expects.

### Calling V from C

Mark the functions C should see with `@[export: 'name']`:

```v no_run
@[export: 'v_add']
fn add(a int, b int) int {
	return a + b
}
```

Build it as a shared library:

```bash
v -shared -o libvmath.so mylib.v
```

On the C side, the exported symbol is `v_add`:

```c
#include <stdio.h>

// V's int is 64-bit on 64-bit targets: match it with long long.
extern long long v_add(long long a, long long b);

int main() {
	printf("%lld\n", v_add(2, 3));
	return 0;
}
```

```bash
gcc main.c libvmath.so -o main
```

Only `@[export]` functions are visible in the library - a plain V function is not.
If the C side is part of a bigger build, you can also ask V for C source and
compile it yourself:

```bash
v -o out.c mylib.v
```

### Inline assembly

For the rare routine V cannot express, V has `asm` blocks:

```v ignore
a := 100
mut c := 0
asm amd64 {
	mov rax, a
	mov c, rax
	; =r (c) as c // output
	; r (a) as a  // input
}
println(c)
```

Structured blocks are supported for `amd64` and `x86`, and the C backend lowers structured blocks for several other architectures (`arm32`, `arm64`, `riscv64`, `ppc64`, `s390x`, `loongarch64` and more) when the target matches; `raw` blocks hold GNU assembler templates. Prefer plain V or a C wrapper: assembly is architecture-specific and only partly checked by the compiler.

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

## Next

[Chapter 17: Advanced Features](ch17-advanced-features.md)
