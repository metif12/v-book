# Callback'ler

Fonksiyon pointer'ı alan bir C fonksiyonu, imzası uyan bir V fonksiyonunu kabul eder. En küçük örnek `atexit`'tir:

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

Daha ilginç durum, C'nin karşılaştırma fonksiyonunuzu birçok kez çağırdığı `qsort`'tur:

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

Callback tipsiz pointer'lar alır, bu yüzden onları `unsafe` içinde `&int`'e geri dönüştürür. `nums.data` dizinin tamponu, `nums.len` uzunluğu ve `sizeof(int)` öğe boyutudur - üçü de `qsort`'un beklediği şeydir.
