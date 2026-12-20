# Calling V from C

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
