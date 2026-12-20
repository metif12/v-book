# C سے V کو کال کرنا

جن فنکشنز کو C کو دیکھنا چاہیے انہیں `@[export: 'name']` سے نشان زد کریں:

```v no_run
@[export: 'v_add']
fn add(a int, b int) int {
	return a + b
}
```

اسے مشترکہ لائبریری کے طور پر بنائیں:

```bash
v -shared -o libvmath.so mylib.v
```

C طرف، برآمد شدہ علامت `v_add` ہے:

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

لائبریری میں صرف `@[export]` فنکشنز نظر آتے ہیں - سادہ V فنکشن نہیں۔
اگر C طرف کسی بڑے بلڈ کا حصہ ہو، تو آپ V سے C سورس بھی منگوا کر خود
کمپائل کر سکتے ہیں:

```bash
v -o out.c mylib.v
```
