# Callbacks

함수 포인터를 받는 C 함수는 시그니처가 맞는 V 함수를 받아들입니다. `atexit`이 가장 작은 예입니다:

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

더 흥미로운 경우는 `qsort`입니다. C가 비교 함수를 여러 번 호출합니다:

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

콜백은 타입 없는 포인터를 받으므로, `unsafe` 안에서 `&int`로 되돌려 캐스트합니다. `nums.data`는 배열의 버퍼, `nums.len`은 길이, `sizeof(int)`는 원소 크기입니다 - 셋 다 `qsort`가 기대하는 것입니다.
