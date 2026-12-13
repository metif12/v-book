# پیوست E: مرجع همکاری V و C

V از طریق C کامپایل می‌شود، بنابراین صحبت با C مستقیم است: هدر را include کنید، تابع را اعلان کنید، و V فراخوانی را تولید می‌کند. این پیوست مرجع سریع است؛ تور راهنما [فصل ۱۶: همکاری با C](ch16-c-interop.md) است.

یک قرارداد که از روز اول ارزش پیروی دارد: فراخوانی‌های `C.` را در فایل‌هایی به نام `foo.c.v` نگه دارید (و فراخوانی‌های `JS.` را در `foo.js.v`). آنگاه کامپایلر می‌داند کدام کد مخصوص backend است، و `-Wimpure-v` می‌تواند فراخوانی همکاری‌ای که به کد معمولی فرار کرده را علامت بزند.

## شامل کردن هدرها و پاس دادن فلگ‌ها

```v ignore
#include "myheader.h"
#flag -lm
#flag -I/path/to/include
#flag -L/path/to/lib
```

`#include` هدر C را در C تولیدشده می‌چسباند. `#flag` یک فلگ را برای این ماژول به کامپایلر C می‌دهد - کتابخانه‌ها (`-l`)، مسیرهای include (`-I`) و مسیرهای کتابخانه (`-L`).

## اعلان توابع C

یک تابع C مثل تابع V اعلان می‌شود با `C.` در نامش و بدون بدنه:

```v ignore
fn C.my_c_function(int) int
fn C.sqrt(f64) f64
```

اینجا یکی که اجرا می‌شود:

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

## انواع در دو سوی مرز

| C | V |
|---|---|
| `int` | `int` |
| `float` | `f32` |
| `double` | `f64` |
| `void*` | `voidptr` |
| `T*` | `&T` |

رشته‌های ثابت C به صورت `c'text'` نوشته می‌شوند.

## صدور توابع V به C

```v ignore
@[export: 'my_v_function']
fn my_v_function(x int) int {
	return x * 2
}
```

سمت C تابعی به نام `my_v_function` می‌بیند.

## قواعد حافظه

- اشاره‌گر V که به C داده می‌شود نباید وقتی C آن را نگه داشته آزاد یا جابه‌جا شود.
- C نباید اشاره‌گر را پس از خروج شیء V از محدوده نگه دارد.
- هر بلوک `unsafe` را تا جای ممکن کوچک نگه دارید، با کامنتی که می‌گوید چرا درست است.

## ساخت

```bash
v main.v                      # default C backend
v -cc gcc main.v              # choose the C compiler
v -cflags "-O2" main.v        # extra C compiler flags
v -shared -o libmylib.so mylib.v   # build a shared library
```

## مرجع

| شکل | معنی |
|---|---|
| `#include "x.h"` | شامل کردن یک هدر C |
| `#flag -lm` | پاس دادن یک فلگ به کامپایلر C |
| `fn C.f(int) int` | اعلان یک تابع C |
| `c'text'` | رشته ثابت C |
| `@[export: 'name']` | صدور تابع V زیر یک نام C |
| `voidptr` | اشاره‌گر C بی‌نوع |
| `unsafe { ... }` | کار با اشاره‌گر که کامپایلر نمی‌تواند بررسی کند |

## بعدی

[پیوست F: ترجمه‌ها](appendix-f-translations.md)
