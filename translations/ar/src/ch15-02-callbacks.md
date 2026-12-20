# الاستدعاءات الراجعة

دالة C التي تأخذ مؤشر دالة تقبل دالة V بتوقيع مطابق.
`atexit` أصغر مثال:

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

الحالة الأكثر إثارةً هي `qsort`، حيث تستدعي C دالة المقارنة عدة
مرات:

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

الاستدعاء الراجع يستقبل مؤشرات بلا نوع، فيحوّلها إلى `&int` داخل
`unsafe`. `nums.data` مخزن المصفوفة، و`nums.len` طولها، و
`sizeof(int)` حجم العنصر - الثلاثة هي ما يتوقعه `qsort`.
