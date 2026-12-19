# Callbacks

Une fonction C qui prend un pointeur de fonction accepte une fonction V de signature correspondante. `atexit` est le plus petit exemple :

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

Le cas plus intéressant est `qsort`, où C appelle votre fonction de comparaison de nombreuses fois :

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

Le callback reçoit des pointeurs non typés, donc il les retransforme en `&int` dans `unsafe`. `nums.data` est le tampon du tableau, `nums.len` sa longueur, et `sizeof(int)` la taille des éléments - les trois correspondent à ce qu'attend `qsort`.
