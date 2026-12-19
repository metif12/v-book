# Callbacks

接受函数指针的 C 函数可以接受签名匹配的 V 函数。
`atexit` 是最小的例子：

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

更有意思的情况是 `qsort`，C 会多次调用你的比较函数：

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

回调接收无类型指针，所以它在
`unsafe` 中把它们转换回 `&int`。`nums.data` 是数组的缓冲区，`nums.len` 是它的长度，
`sizeof(int)` 是元素大小——三者都是 `qsort` 期望的。
