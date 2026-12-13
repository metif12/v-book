# অধ্যায় 16: C ইন্টরপ

V C-তে কম্পাইল হয়, আর তা C ইন্টরপকে অস্বাভাবিকভাবে সরাসরি করে তোলে: একটি C হেডার include করুন, দরকারি ফাংশনগুলো V দিকে আবার ঘোষণা করুন, আর সেগুলো কল করুন। একই দরজা দুইদিকেই খোলে - `@[export]` চিহ্নিত V ফাংশন C থেকে লিংক করা যায়। এই অধ্যায়ে C কল করা, C থেকে কল হওয়া, আর সেই টাইপ ও মেমোরি নিয়ম যা ঠিক করে সীমানা নিরাপদ কি না।

পারলে `C.` কলগুলো `foo.c.v` নামের ফাইলে রাখুন: প্রত্যয়টি কম্পাইলারকে (আর পাঠককে) বলে ফাইলটি backend-নির্দিষ্ট, আর `-Wimpure-v` সাধারণ কোডে পালিয়ে আসা ইন্টরপ চিহ্নিত করে।

## মূল বিষয়

### C ফাংশন কল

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

### C স্ট্রিং লিটারাল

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

### V স্ট্রিং C-তে পাঠানো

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

### ভ্যারিয়াডিক C ফাংশন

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

### Callback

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

### C থেকে V কল

C যে ফাংশন দেখবে সেগুলো `@[export: 'name']` দিয়ে চিহ্নিত করুন:

```v no_run
@[export: 'v_add']
fn add(a int, b int) int {
	return a + b
}
```

এটি শেয়ার্ড লাইব্রেরি হিসেবে বিল্ড করুন:

```bash
v -shared -o libvmath.so mylib.v
```

C দিকে এক্সপোর্ট করা symbol হল `v_add`:

```c
#include <stdio.h>

// V's int is 64-bit on 64-bit targets: match it with long long.
extern long long v_add(long long a, long long b);

int main() {
	printf("%lld\n", v_add(2, 3));
	return 0;
}
```

```bash
gcc main.c libvmath.so -o main
```

লাইব্রেরিতে শুধু `@[export]` ফাংশন দেখা যায় - সাধারণ V ফাংশন নয়। C দিকটি বড় বিল্ডের অংশ হলে V-এর কাছে C সোর্সও চাইতে পারেন আর নিজে কম্পাইল করতে পারেন:

```bash
v -o out.c mylib.v
```

## আরও গভীরে

### C struct

C struct আবার ঘোষণা করা হয় `struct C.Name` হিসেবে। শুধু যে ফিল্ড ব্যবহার করেন সেগুলো দরকার, কিন্তু তাদের টাইপ আর ক্রম C সংজ্ঞার সাথে মিলতে হবে। C `int` 32 বিট, তাই ফিল্ডের টাইপ `i32` - V-এর নিজের `int` 64-বিট টার্গেটে 64 বিট:

```v
#include <time.h>

struct C.tm {
	tm_sec  i32
	tm_min  i32
	tm_hour i32
	tm_mday i32
	tm_mon  i32
	tm_year i32
}

fn C.gmtime(&i64) &C.tm

fn main() {
	t := i64(0)
	tm := C.gmtime(&t)
	println('${tm.tm_year + 1900}-${tm.tm_mon + 1}-${tm.tm_mday}')
}
```
```output
1970-1-1
```

Epoch একটি নির্দিষ্ট টাইমস্ট্যাম্প, তাই আউটপুট আজকের তারিখের উপর নির্ভর করে না। `C.gmtime` pointer ফেরত দেয়, আর V ফিল্ডগুলো স্বয়ংক্রিয়ভাবে ডিরেফারেন্স করে।

C টাইপ অ্যানোনিমাস struct-এর typedef হলে `@[typedef]` যোগ করুন। `FILE`-এর মতো opaque হ্যান্ডেলে শুধু নাম দরকার - কোনো ফিল্ড নয় - কারণ V কেবল pointer-টাই ছোঁয়:

```v ignore
#include <stdio.h>

@[typedef]
struct C.FILE {}

fn C.fopen(const_filename &char, const_mode &char) &C.FILE
fn C.fclose(stream &C.FILE) int
```

### ডিরেক্টিভ আর ফ্ল্যাগ

| ডিরেক্টিভ | প্রভাব |
|---|---|
| `#include "file.h"` | জেনারেট হওয়া C-তে হেডার পেস্ট করে |
| `#include <file.h>` | একই, সিস্টেম হেডারের জন্য |
| `#flag -lm` | C কম্পাইলার/লিংকারকে ফ্ল্যাগ পাঠায় |
| `#flag -I/path` | include ডিরেক্টরি যোগ করে |
| `#flag -L/path` | লাইব্রেরি ডিরেক্টরি যোগ করে |
| `#flag linux -lm` | শুধু Linux টার্গেটে ফ্ল্যাগ প্রয়োগ |

প্রতিটি ফ্ল্যাগ নিজের লাইনে। `#include` শুধু C দিকে প্রভাব ফেলে: আপনি যা কল করেন তার জন্য V-এর এখনো `fn C.` ঘোষণা দরকার।

### সীমানা জুড়ে টাইপ

| C | V |
|---|---|
| `int` (struct ফিল্ড) | `i32` |
| `int` (ফাংশন সিগনেচার) | `int` |
| `unsigned` / `size_t` | `uint` |
| `float` / `double` | `f32` / `f64` |
| `char*` | `charptr` বা `&char` |
| `const char*` | `const_name &char` |
| `void*` | `voidptr` |
| `T*` | `&T` |
| ফাংশন pointer | `fn (...) ...` |

`C.int` এমন টাইপ নয় যা V এক্সপ্রেশনে ব্যবহার করা যায় - `C.int(42)` অজানা C ফাংশন নিয়ে এরর। V-এর নিজের টাইপ ব্যবহার করুন; উপরের ম্যাপিং C দিক কী দেখবে তা।

### `unsafe` আর মেমোরি

Pointer কাস্ট আর C pointer দিয়ে পড়তে `unsafe` লাগে:

```v ignore
raw := voidptr(0)
ip := unsafe { &int(raw) }   // treat a voidptr as &int
val := unsafe { *ip }        // read through it
```

এটি নিরাপদ রাখার নিয়ম:

- C-কে পাঠানো pointer C যতক্ষণ ব্যবহার করে ততক্ষণ বৈধ থাকতে হবে। মালিক V মানকে স্কোপ ছাড়তে দেবেন না, আর GC-কে তা সরাতে দেবেন না।
- V-তে রাখা C pointer যে C অবজেক্টে পয়েন্ট করে তার চেয়ে বেশি বাঁচতে পারবে না।
- প্রতিটি `unsafe` ব্লক ছোট রাখুন আর কেন কাস্টটি বৈধ তা কমেন্ট করুন।

### C থেকে V-তে অনুবাদ

`v translate` C সোর্সকে V-তে রূপান্তর করে:

```bash
v translate myheader.h
```

এটি বাইরের C2V টুলের উপর নির্ভর করে, যা V প্রথমবার ব্যবহারে `~/.vmodules/c2v`-তে ডাউনলোড করে। ফলাফল একটি সূচনা বিন্দু: অনূদিত কোডে প্রায়ই পরিষ্কার করা লাগে, আর V-নির্দিষ্ট টাইপ (`char*`-এর বদলে `string`) হাতে গ্রহণ করতে হয়।

## সাধারণ ভুল

| ভুল | যা হয় | সমাধান |
|---|---|---|
| `C.int(42)` | কম্পাইল এরর: unknown C function | `i32(42)` বা `int(42)` ব্যবহার করুন |
| `c'hello ${name}'` | টেক্সট আক্ষরিকভাবে নেওয়া হয় | V স্ট্রিং বানিয়ে `.str` পাঠান |
| `fn C.` ঘোষণা না থাকা | কম্পাইল এরর: unknown function | V টাইপ দিয়ে C ফাংশন ঘোষণা করুন |
| `#include` না থাকা | C কম্পাইলারের এরর, V এরর নয় | হেডার যোগ করুন |
| Linux-এ `-lm` না থাকা | `sqrt`, `sin`, ...-এর লিংকার এরর | `#flag linux -lm` |
| আবার ঘোষিত C struct-এ `int` ফিল্ড | 64-বিটে ভুল আকার ও লেআউট | `i32` ব্যবহার করুন |
| মালিক মরে যাওয়ার পর C pointer পড়া | অনির্ধারিত আচরণ | মালিককে বাঁচিয়ে রাখুন |
| `unsafe`-এর বাইরে `cstring_to_vstring(p)` | Unsafe কলে কম্পাইলারের ওয়ার্নিং | `unsafe { }`-এ মোড়ান |

## রেফারেন্স

| রূপ | অর্থ |
|---|---|
| `#include <x.h>` | C হেডার include |
| `#flag -lm` | কম্পাইলার/লিংকার ফ্ল্যাগ পাঠান |
| `fn C.name(args) ret` | C ফাংশন ঘোষণা |
| `c'text'` | C স্ট্রিং লিটারাল (ইন্টারপোলেশন নেই) |
| `s.str` | V স্ট্রিংয়ের পেছনের `char*` |
| `unsafe { cstring_to_vstring(p) }` | C স্ট্রিং V স্ট্রিংয়ে কপি |
| `struct C.Name { ... }` | C struct আবার ঘোষণা |
| `@[typedef] struct C.Name {}` | typedef করা C struct আবার ঘোষণা |
| `@[export: 'name']` | V ফাংশন C-তে এক্সপোর্ট |
| `voidptr` / `byteptr` / `charptr` | টাইপহীন / বাইট / টেক্সট pointer |
| `v -shared -o lib.so file.v` | শেয়ার্ড লাইব্রেরি বিল্ড |
| `v -o out.c file.v` | কম্পাইল না করে C বের করে |
| `v translate file.c` | C থেকে V-তে অনুবাদ (C2V দরকার) |

## অনুশীলনী

1. `<stdlib.h>` থেকে C-র `abs` `int`-এর জন্য ঘোষণা ও কল করুন, তারপর `<math.h>` থেকে C-র `fabs` `f64`-এর জন্য।
2. V ফাংশন `fn clamp(x int, lo int, hi int) int` লিখুন, `v_clamp` হিসেবে এক্সপোর্ট করুন, আর শেয়ার্ড লাইব্রেরি হিসেবে বিল্ড করুন। `objdump -p lib.dll | findstr v_clamp` (বা Unix-এ `nm`) দিয়ে symbol যাচাই করুন।
3. `qsort` আর V callback দিয়ে স্ট্রিংয়ের অ্যারে C-তে সাজান। ইঙ্গিত: এলিমেন্টগুলো `&char` pointer, আর callback `C.strcmp` দিয়ে দুটি `&&char` মান তুলনা করে।

## পরবর্তী

[অধ্যায় 17: অ্যাডভান্সড ফিচার](ch17-advanced-features.md)
