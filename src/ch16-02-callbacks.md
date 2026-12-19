# Callbacks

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
