# فراخوانی V از C

توابعی که C باید ببیند را با `@[export: 'name']` علامت بزنید:

```v no_run
@[export: 'v_add']
fn add(a int, b int) int {
	return a + b
}
```

آن را به عنوان کتابخانه مشترک بسازید:

```bash
v -shared -o libvmath.so mylib.v
```

در سمت C، نماد صادرشده `v_add` است:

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

فقط توابع `@[export]` در کتابخانه قابل مشاهده‌اند - تابع ساده V نه. اگر سمت C بخشی از ساخت بزرگ‌تری است، می‌توانید از V سورس C هم بخواهید و خودتان کامپایل کنید:

```bash
v -o out.c mylib.v
```
