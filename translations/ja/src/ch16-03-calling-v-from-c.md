# Calling V from C

Cに見せたい関数を`@[export: 'name']`で印します：

```v no_run
@[export: 'v_add']
fn add(a int, b int) int {
	return a + b
}
```

共有ライブラリとしてビルドします：

```bash
v -shared -o libvmath.so mylib.v
```

C側ではエクスポートされたシンボルは`v_add`です：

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

ライブラリで見えるのは`@[export]`の関数だけです - 普通のVの関数は見えません。C側がより大きなビルドの一部なら、VにCのソースを出させて自分でコンパイルすることもできます：

```bash
v -o out.c mylib.v
```
