# callbackها

تابع C که اشاره‌گر تابع می‌گیرد، تابع V با امضای منطبق را می‌پذیرد. `atexit` کوچک‌ترین مثال است:

```v
#include <stdio.h>
#include <stdlib.h>

fn C.atexit(fn ())

fn goodbye() {
	println('goodbye from V')
}

fn main() {
	C.atexit(goodbye)
	println('main ends')
}
```
```output
main ends
goodbye from V
```

مورد جالب‌تر `qsort` است، جایی که C تابع مقایسه شما را بارها صدا می‌زند:

```v
#include <stdlib.h>

fn C.qsort(base voidptr, nmemb uint, size uint, compar fn (const_a voidptr, const_b voidptr) int)

fn compare(a voidptr, b voidptr) int {
	va := unsafe { &int(a) }
	vb := unsafe { &int(b) }
	return *va - *vb
}

fn main() {
	mut nums := [3, 1, 2]
	C.qsort(nums.data, nums.len, sizeof(int), compare)
	println(nums)
}
```
```output
[1, 2, 3]
```

کال‌بک اشاره‌گرهای بی‌نوع می‌گیرد، پس آن‌ها را داخل `unsafe` به `&int` برمی‌گرداند. `nums.data` بافر آرایه است، `nums.len` طولش و `sizeof(int)` اندازه عنصر - هر سه همان چیزی است که `qsort` انتظار دارد.
