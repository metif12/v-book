# Calling V from C

用 `@[export: 'name']` 标记 C 应该看到的函数：

```v no_run
@[export: 'v_add']
fn add(a int, b int) int {
	return a + b
}
```

把它构建为共享库：

```bash
v -shared -o libvmath.so mylib.v
```

在 C 侧，导出的符号是 `v_add`：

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

只有 `@[export]` 函数在库中可见——普通的 V 函数不可见。
如果 C 侧属于更大的构建，你也可以向 V 要 C 源码并
自己编译：

```bash
v -o out.c mylib.v
```
