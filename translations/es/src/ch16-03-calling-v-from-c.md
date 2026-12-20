# Llamar a V desde C

Marca las funciones que C debe ver con `@[export: 'name']`:

```v no_run
@[export: 'v_add']
fn add(a int, b int) int {
	return a + b
}
```

Compílala como biblioteca compartida:

```bash
v -shared -o libvmath.so mylib.v
```

En el lado C, el símbolo exportado es `v_add`:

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

Solo las funciones `@[export]` son visibles en la biblioteca - una función V simple no lo es. Si el lado C forma parte de una compilación más grande, también puedes pedir a V el código C y compilarlo tú:

```bash
v -o out.c mylib.v
```
