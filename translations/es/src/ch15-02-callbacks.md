# Callbacks

Una función C que recibe un puntero a función acepta una función V con firma coincidente. `atexit` es el ejemplo más pequeño:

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

El caso más interesante es `qsort`, donde C llama tu función de comparación muchas veces:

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

El callback recibe punteros sin tipo, así que los convierte de vuelta a `&int` dentro de `unsafe`. `nums.data` es el buffer del array, `nums.len` su longitud, y `sizeof(int)` el tamaño de elemento - los tres son lo que espera `qsort`.
