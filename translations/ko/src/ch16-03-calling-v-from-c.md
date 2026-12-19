# Calling V from C

C가 보아야 할 함수를 `@[export: 'name']`으로 표시하세요:

```v no_run
@[export: 'v_add']
fn add(a int, b int) int {
	return a + b
}
```

공유 라이브러리로 빌드하세요:

```bash
v -shared -o libvmath.so mylib.v
```

C 쪽에서는 내보낸 심볼이 `v_add`입니다:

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

`@[export]` 함수만 라이브러리에서 보입니다 - 평범한 V 함수는 그렇지 않습니다. C 쪽이 더 큰 빌드의 일부라면, V에 C 소스를 요청해 직접 컴파일할 수도 있습니다:

```bash
v -o out.c mylib.v
```
