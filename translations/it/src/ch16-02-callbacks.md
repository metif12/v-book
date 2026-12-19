# Callbacks

Una funzione C che prende un puntatore a funzione accetta una funzione V con firma
corrispondente. `atexit` è l'esempio più piccolo:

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

Il caso più interessante è `qsort`, dove C chiama la tua funzione di confronto
molte volte:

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

Il callback riceve puntatori non tipizzati, quindi li casta di nuovo a `&int` dentro
`unsafe`. `nums.data` è il buffer dell'array, `nums.len` la sua lunghezza, e
`sizeof(int)` la dimensione dell'elemento - tutti e tre sono ciò che `qsort` si aspetta.
