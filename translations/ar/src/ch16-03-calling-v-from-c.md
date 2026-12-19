# Calling V from C

علّم الدوال التي يجب أن تراها C بـ `@[export: 'name']`:

```v no_run
@[export: 'v_add']
fn add(a int, b int) int {
	return a + b
}
```

ابنِها كمكتبة مشتركة:

```bash
v -shared -o libvmath.so mylib.v
```

على جانب C، الرمز المصدَّر هو `v_add`:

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

الدوال المعلَّمة `@[export]` فقط مرئية في المكتبة - أما دالة V العادية فليست كذلك.
إذا كان جانب C جزءاً من بناء أكبر، يمكنك أيضاً طلب مصدر C من V
وتصريفه بنفسك:

```bash
v -o out.c mylib.v
```
