# Calling C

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

## C string literals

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

## Passing V strings to C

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

## Variadic C functions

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
