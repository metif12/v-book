# অতিরিক্ত E: V এবং C ইন্টরপ রেফারেন্স

V C-র মাধ্যমে কম্পাইল হয়, তাই C-র সাথে কথা বলা সরাসরি: হেডার include করুন, ফাংশন ঘোষণা করুন, আর V কলটি জেনারেট করে। এই অতিরিক্তটি দ্রুত রেফারেন্স; নির্দেশিত ভ্রমণ আছে [অধ্যায় 16: C ইন্টরপ](ch16-c-interop.md)-এ।

প্রথম দিন থেকেই অনুসরণ করার মতো একটি রীতি: `C.` কলগুলো `foo.c.v` নামের ফাইলে রাখুন (আর `JS.` কল `foo.js.v`-এ)। তাহলে কম্পাইলার জানে কোন কোড backend-নির্দিষ্ট, আর `-Wimpure-v` সাধারণ কোডে পালিয়ে আসা ইন্টরপ কল চিহ্নিত করতে পারে।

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

[অতিরিক্ত F: অনুবাদ](appendix-f-translations.md)
