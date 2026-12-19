# Calling C

```v
#flag linux -lm
#include <math.h>

fn C.sqrt(f64) f64

fn main() {
	println(C.sqrt(16.0))
}
```
```output
4.0
```

তিনটি লাইন কাজটি করে:

- `#include <math.h>` জেনারেট হওয়া C-তে পেস্ট হয়, তাই C কম্পাইলার আসল
  ঘোষণাটি দেখে।
- `fn C.sqrt(f64) f64` শুধু যে ফাংশনটি কল করেন তা V টাইপ দিয়ে আবার ঘোষণা করে।
  V হেডার parse করে না, তাই এই লাইন লেখার আগে `sqrt` সম্পর্কে কিছু জানে না।
  এর বডি লাগে না - ইমপ্লিমেন্টেশন C লাইব্রেরিতে।
- `#flag linux -lm` শুধু Linux-এ C লিংকারকে `-lm` পাঠায়, যেখানে `sqrt` ম্যাথ
  লাইব্রেরিতে থাকে। Windows-এ লাইনটি উপেক্ষিত হয় আর প্রোগ্রাম তবুও বিল্ড হয়।

`C.` ঘোষণায় প্যারামিটারের নাম ঐচ্ছিক; শুধু টাইপগুলোই গুরুত্বপূর্ণ।

## C স্ট্রিং লিটারাল

টেক্সট নেওয়া C ফাংশন সাধারণত `char*` নেয়। V-তে C স্ট্রিং লিটারাল `c'...'` দিয়ে লিখুন - এটি শূন্য-টার্মিনেটেড C স্ট্রিং, V স্ট্রিং নয়:

```v
#include <stdio.h>

fn C.puts(byteptr) int

fn main() {
	C.puts(c'Hello, World!')
}
```
```output
Hello, World!
```

`byteptr` কাঁচা বাইটের pointer - `puts` তার C স্ট্রিং আর্গুমেন্টের জন্য যে টাইপ নেয়। সাধারণ V স্ট্রিংয়ের বিপরীতে `c'...'` ইন্টারপোলেট করে **না**:

```v
#include <stdio.h>

fn C.puts(byteptr) int

fn main() {
	name := 'V'
	println(name)
	C.puts(c'hello ${name}')
}
```
```output
V
hello ${name}
```

এটি আক্ষরিক টেক্সট `hello ${name}` প্রিন্ট করে। আগে V দিকে স্ট্রিং বানান, তারপর তার C রূপ পাঠান।

## V স্ট্রিং C-তে পাঠানো

একটি V স্ট্রিং শূন্য-টার্মিনেটেড, আর তার `str` ফিল্ডই অন্তর্নিহিত `char*`। প্যারামিটার `charptr` (বা `&char`) হিসেবে ঘোষণা করে `s.str` পাঠান:

```v
#include <string.h>

fn C.strlen(charptr) uint

fn main() {
	s := 'hello'
	println(s.len)
	println(C.strlen(charptr(s.str)))
	println(C.strlen(c'world'))
}
```
```output
5
5
5
```

রিটার্ন মানের জন্য `uint` C-র `size_t`-এর সাথে মেলে। C pointer ব্যবহার করা পর্যন্ত V স্ট্রিংটি বেঁচে থাকতে হবে - যা এখানে নিশ্চিত, কারণ কলটি `s` স্কোপ ছাড়ার আগেই ফেরত আসে।

উল্টো দিকে, `cstring_to_vstring` একটি C স্ট্রিং V স্ট্রিংয়ে কপি করে। এটি unsafe কারণ V pointer বৈধ বা টার্মিনেটেড কি না যাচাই করতে পারে না:

```v
#include <stdlib.h>

fn C.getenv(&char) &char

fn main() {
	p := C.getenv(c'PATH')
	if p == unsafe { nil } {
		println('PATH is not set')
		return
	}
	s := unsafe { cstring_to_vstring(p) }
	println(s.len > 0)
}
```
```output
true
```

## ভ্যারিয়াডিক C ফাংশন

`printf` আর তার পরিবার একটি ফরম্যাটের সাথে পরিবর্তনশীল সংখ্যক আর্গুমেন্ট নেয়। V সেগুলো `...voidptr` হিসেবে ঘোষণা করে, আর ফরম্যাট প্যারামিটার `const_format &char` যাতে `const` হারিয়ে না যায়:

```v
#include <stdio.h>

fn C.printf(const_format &char, ...voidptr) int

fn main() {
	name := 'V'
	C.printf(c'hello %s\n', name.str)
	C.printf(c'number %d\n', 42)
}
```
```output
hello V
number 42
```

V স্ট্রিংয়ের জন্য `name.str` আর সংখ্যার জন্য মানটিই পাঠান। C কম্পাইলার আর্গুমেন্টের সাথে ফরম্যাট যাচাই করতে পারে না - ভুল `%` স্পেসিফায়ার V এরর নয়, অনির্ধারিত আচরণ।
