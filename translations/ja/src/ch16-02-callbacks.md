# Callbacks

関数ポインタを取るC関数は、一致するシグネチャのVの関数を受け入れます。`atexit`が最小の例です：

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

もっと興味深いのは`qsort`で、Cが比較関数を何度も呼びます：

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

コールバックは型のないポインタを受け取るので、`unsafe`の中で`&int`にキャストし直します。`nums.data`は配列のバッファ、`nums.len`は長さ、`sizeof(int)`は要素のサイズ - 3つとも`qsort`が期待するものです。
