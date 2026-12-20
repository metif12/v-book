# Chamar V a partir de C

Marque as funções que C deve ver com `@[export: 'name']`:

```v no_run
@[export: 'v_add']
fn add(a int, b int) int {
	return a + b
}
```

Compile como biblioteca compartilhada:

```bash
v -shared -o libvmath.so mylib.v
```

No lado C, o símbolo exportado é `v_add`:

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

Apenas funções `@[export]` são visíveis na biblioteca - uma função V comum não é.
Se o lado C faz parte de um build maior, você também pode pedir o código C a V e
compilá-lo você mesmo:

```bash
v -o out.c mylib.v
```
