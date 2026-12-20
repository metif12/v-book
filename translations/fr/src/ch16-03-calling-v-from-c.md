# Appeler V depuis C

Marquez les fonctions que C doit voir avec `@[export: 'name']` :

```v no_run
@[export: 'v_add']
fn add(a int, b int) int {
	return a + b
}
```

Compilez-la en bibliothèque partagée :

```bash
v -shared -o libvmath.so mylib.v
```

Côté C, le symbole exporté est `v_add` :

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

Seules les fonctions `@[export]` sont visibles dans la bibliothèque - une fonction V simple ne l'est pas. Si le côté C fait partie d'une compilation plus large, vous pouvez aussi demander à V la source C et la compiler vous-même :

```bash
v -o out.c mylib.v
```
