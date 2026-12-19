# Calling V from C

Markieren Sie die Funktionen, die C sehen soll, mit `@[export: 'name']`:

```v no_run
@[export: 'v_add']
fn add(a int, b int) int {
	return a + b
}
```

Bauen Sie es als Shared Library:

```bash
v -shared -o libvmath.so mylib.v
```

Auf der C-Seite ist das exportierte Symbol `v_add`:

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

Nur `@[export]`-Funktionen sind in der Bibliothek sichtbar - eine gewöhnliche V-Funktion nicht. Wenn die C-Seite Teil eines größeren Builds ist, können Sie V auch um C-Quellcode bitten und ihn selbst kompilieren:

```bash
v -o out.c mylib.v
```
