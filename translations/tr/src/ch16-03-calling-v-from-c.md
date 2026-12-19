# Calling V from C

C'nin görmesi gereken fonksiyonları `@[export: 'name']` ile işaretleyin:

```v no_run
@[export: 'v_add']
fn add(a int, b int) int {
	return a + b
}
```

Onu paylaşımlı bir kütüphane olarak derleyin:

```bash
v -shared -o libvmath.so mylib.v
```

C tarafında dışa aktarılan sembol `v_add`'dir:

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

Kütüphanede yalnızca `@[export]` fonksiyonlar görünür - düz bir V fonksiyonu değil. C tarafı daha büyük bir derlemenin parçasıysa V'den C kaynağı isteyip kendiniz derleyebilirsiniz:

```bash
v -o out.c mylib.v
```
