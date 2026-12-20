# Memanggil V dari C

Tandai fungsi yang harus dilihat C dengan `@[export: 'name']`:

```v no_run
@[export: 'v_add']
fn add(a int, b int) int {
	return a + b
}
```

Bangun sebagai shared library:

```bash
v -shared -o libvmath.so mylib.v
```

Di sisi C, simbol yang diekspor adalah `v_add`:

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

Hanya fungsi `@[export]` yang terlihat di library - fungsi V biasa tidak. Jika sisi C adalah bagian dari build yang lebih besar, Anda juga bisa meminta C source ke V lalu mengompilasinya sendiri:

```bash
v -o out.c mylib.v
```
