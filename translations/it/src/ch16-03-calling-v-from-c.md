# Calling V from C

Marca le funzioni che il C deve vedere con `@[export: 'name']`:

```v no_run
@[export: 'v_add']
fn add(a int, b int) int {
	return a + b
}
```

Compilalo come libreria condivisa:

```bash
v -shared -o libvmath.so mylib.v
```

Dal lato C, il simbolo esportato è `v_add`:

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

Solo le funzioni `@[export]` sono visibili nella libreria - una normale funzione V no.
Se il lato C fa parte di una build più grande, puoi anche chiedere a V il sorgente C e
compilarlo tu:

```bash
v -o out.c mylib.v
```
