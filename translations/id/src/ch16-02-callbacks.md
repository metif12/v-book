# Callbacks

Fungsi C yang menerima pointer fungsi menerima fungsi V dengan signature yang cocok. `atexit` adalah contoh terkecil:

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

Kasus yang lebih menarik adalah `qsort`, di mana C memanggil fungsi perbandingan Anda berkali-kali:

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

Callback menerima pointer tanpa tipe, jadi ia meng-cast-nya kembali ke `&int` di dalam `unsafe`. `nums.data` adalah buffer array, `nums.len` panjangnya, dan `sizeof(int)` ukuran elemennya - ketiganya persis yang diharapkan `qsort`.
