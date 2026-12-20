# Callbacks

Uma função C que recebe um ponteiro de função aceita uma função V com assinatura
correspondente. `atexit` é o menor exemplo:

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

O caso mais interessante é `qsort`, onde C chama sua função de comparação
muitas vezes:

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

O callback recebe ponteiros sem tipo, então ele os converte de volta para `&int` dentro de
`unsafe`. `nums.data` é o buffer do array, `nums.len` seu comprimento, e
`sizeof(int)` o tamanho do elemento - os três são o que `qsort` espera.
