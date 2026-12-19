# Calling V from C

Пометьте функции, которые должен видеть C, через `@[export: 'name']`:

```v no_run
@[export: 'v_add']
fn add(a int, b int) int {
	return a + b
}
```

Соберите это как разделяемую библиотеку:

```bash
v -shared -o libvmath.so mylib.v
```

На стороне C экспортируемый символ - `v_add`:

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

В библиотеке видны только функции `@[export]` - обычная функция V нет.
Если сторона C входит в большую сборку, вы также можете попросить у V исходник на C и
скомпилировать его сами:

```bash
v -o out.c mylib.v
```
