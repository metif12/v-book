# Callbacks

Eine C-Funktion, die einen Funktionspointer annimmt, akzeptiert eine V-Funktion mit passender Signatur. `atexit` ist das kleinste Beispiel:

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

Der interessantere Fall ist `qsort`, wo C Ihre Vergleichsfunktion viele Male aufruft:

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

Der Callback erhält untypisierte Pointer, er castet sie also innerhalb von `unsafe` zurück zu `&int`. `nums.data` ist der Puffer des Arrays, `nums.len` seine Länge und `sizeof(int)` die Elementgröße - alle drei sind, was `qsort` erwartet.
