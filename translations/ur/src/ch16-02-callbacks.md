# Callbacks

جو C فنکشن فنکشن پوائنٹر لے، وہ مطابق سگنیچر والا V فنکشن قبول کرتا ہے۔
`atexit` سب سے چھوٹی مثال ہے:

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

زیادہ دلچسپ کیس `qsort` ہے، جہاں C آپ کے موازنہ کرنے والے فنکشن کو
کئی بار بلاتا ہے:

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

کال بیک کو بغیر ٹائپ کے پوائنٹرز ملتے ہیں، اس لیے یہ انہیں `unsafe` کے اندر واپس `&int` میں
کاسٹ کرتا ہے۔ `nums.data` ارے کا بفر ہے، `nums.len` اس کی لمبائی، اور
`sizeof(int)` عنصر کا سائز - تینوں وہی ہیں جو `qsort` توقع کرتا ہے۔
