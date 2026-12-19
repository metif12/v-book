# Callbacks

ফাংশন pointer নেওয়া C ফাংশন মিলতে সিগনেচারওয়ালা V ফাংশন গ্রহণ করে। `atexit` সবচেয়ে ছোট উদাহরণ:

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

আরও মজার ক্ষেত্র `qsort`, যেখানে C আপনার তুলনা ফাংশন বহুবার কল করে:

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

Callback টাইপহীন pointer পায়, তাই `unsafe`-এর ভিতরে সেগুলো আবার `&int`-এ কাস্ট করে। `nums.data` অ্যারের বাফার, `nums.len` তার দৈর্ঘ্য, আর `sizeof(int)` এলিমেন্টের আকার - তিনটিই `qsort` যা আশা করে।
