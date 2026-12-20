# অধ্যায় 15: C ইন্টরপ

V C-তে কম্পাইল হয়, আর তা C ইন্টরপকে অস্বাভাবিকভাবে সরাসরি করে তোলে: একটি C হেডার include করুন, দরকারি ফাংশনগুলো V দিকে আবার ঘোষণা করুন, আর সেগুলো কল করুন। একই দরজা দুইদিকেই খোলে - `@[export]` চিহ্নিত V ফাংশন C থেকে লিংক করা যায়। এই অধ্যায়ে C কল করা, C থেকে কল হওয়া, আর সেই টাইপ ও মেমোরি নিয়ম যা ঠিক করে সীমানা নিরাপদ কি না।

পারলে `C.` কলগুলো `foo.c.v` নামের ফাইলে রাখুন: প্রত্যয়টি কম্পাইলারকে (আর পাঠককে) বলে ফাইলটি backend-নির্দিষ্ট, আর `-Wimpure-v` সাধারণ কোডে পালিয়ে আসা ইন্টরপ চিহ্নিত করে।


## এই অধ্যায়ে

- [C কল করা](ch15-01-calling-c.md)
- [কলব্যাক](ch15-02-callbacks.md)
- [C থেকে V কল করা](ch15-03-calling-v-from-c.md)
- [ইনলাইন অ্যাসেম্বলি](ch15-04-inline-assembly.md)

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

## হেডার include আর ফ্ল্যাগ পাঠানো

```v ignore
#include "myheader.h"
#flag -lm
#flag -I/path/to/include
#flag -L/path/to/lib
```

`#include` C হেডার জেনারেট হওয়া C-তে পেস্ট করে। `#flag` এই module-এর জন্য C কম্পাইলারে একটি ফ্ল্যাগ পাঠায় - লাইব্রেরি (`-l`), include পাথ (`-I`) আর লাইব্রেরি পাথ (`-L`)।

## C ফাংশন ঘোষণা

C ফাংশন V ফাংশনের মতোই ঘোষণা করা হয়, নামে `C.` আর কোনো বডি নেই:

```v ignore
fn C.my_c_function(int) int
fn C.sqrt(f64) f64
```

একটি যা চলে:

```v
#flag -lm
#include "math.h"

fn C.sqrt(f64) f64

fn main() {
    println(C.sqrt(16.0))
}
```
```output
4.0
```

## সীমানা জুড়ে টাইপ

| C | V |
|---|---|
| `int` | `int` |
| `float` | `f32` |
| `double` | `f64` |
| `void*` | `voidptr` |
| `T*` | `&T` |

C স্ট্রিং লিটারাল লেখা হয় `c'text'`।

## V ফাংশন C-তে এক্সপোর্ট

```v ignore
@[export: 'my_v_function']
fn my_v_function(x int) int {
	return x * 2
}
```

C দিক `my_v_function` নামের ফাংশন দেখে।

## মেমোরি নিয়ম

- C-কে দেওয়া V pointer C তা ধরে রাখা পর্যন্ত মুক্ত বা সরানো যাবে না।
- V অবজেক্ট স্কোপ ছাড়ার পর C pointer ধরে রাখতে পারবে না।
- প্রতিটি `unsafe` ব্লক যত সম্ভব ছোট রাখুন, কেন তা নিরাপদ তা বলা একটি কমেন্টসহ।

## বিল্ড

```bash
v main.v                      # default C backend
v -cc gcc main.v              # choose the C compiler
v -cflags "-O2" main.v        # extra C compiler flags
v -shared -o libmylib.so mylib.v   # build a shared library
```

## রেফারেন্স

| রূপ | অর্থ |
|---|---|
| `#include "x.h"` | C হেডার include |
| `#flag -lm` | C কম্পাইলারে ফ্ল্যাগ পাঠায় |
| `fn C.f(int) int` | C ফাংশন ঘোষণা |
| `c'text'` | C স্ট্রিং লিটারাল |
| `@[export: 'name']` | C নামে V ফাংশন এক্সপোর্ট |
| `voidptr` | টাইপহীন C pointer |
| `unsafe { ... }` | pointer কাজ যা কম্পাইলার যাচাই করতে পারে না |

## পরবর্তী

[অধ্যায় 16: টেস্টিং](ch16-testing.md)
