# Callbacks

जो C फ़ंक्शन फ़ंक्शन पॉइंटर लेता है वह मिलते सिग्नेचर वाला V फ़ंक्शन स्वीकार करता है।
`atexit` सबसे छोटा उदाहरण है:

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

ज़्यादा दिलचस्प केस `qsort` है, जहाँ C आपका तुलना फ़ंक्शन कई बार कॉल करता है:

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

कॉलबैक को बिना टाइप के पॉइंटर्स मिलते हैं, इसलिए वह उन्हें
`unsafe` के अंदर `&int` में कास्ट करता है। `nums.data` ऐरे का बफ़र है, `nums.len` उसकी लंबाई, और
`sizeof(int)` एलिमेंट का साइज़ - तीनों वही हैं जो `qsort` चाहता है।
