# ضمیمہ E: V اور C انٹراپ کا حوالہ

V C کے ذریعے کمپائل ہوتا ہے، اس لیے C سے بات کرنا براہ راست ہے: ہیڈر شامل کریں،
فنکشن اعلان کریں، اور V کال پیدا کر دیتا ہے۔ یہ ضمیمہ فوری حوالہ ہے؛
رہنمائی والا دورہ [باب ۱۶: C انٹراپ](ch16-c-interop.md) ہے۔

ایک رسم جس کی پہلے دن سے پیروی کرنی چاہیے: `C.` کالوں کو `foo.c.v` نامی فائلوں میں رکھیں
(اور `JS.` کالوں کو `foo.js.v` میں)۔ پھر کمپائلر جانتا ہے کون سا کوڈ بیک اینڈ سے مخصوص ہے،
اور `-Wimpure-v` ایسی انٹراپ کال نشان زد کر سکتا ہے جو عام کوڈ میں گھس آئی ہو۔

## ہیڈر شامل کرنا اور فلیگز دینا

```v ignore
#include "myheader.h"
#flag -lm
#flag -I/path/to/include
#flag -L/path/to/lib
```

`#include` C ہیڈر کو پیدا شدہ C میں پیسٹ کرتا ہے۔ `#flag` اس ماڈیول کے لیے C کمپائلر کو ایک فلیگ دیتا ہے -
لائبریریاں (`-l`)، انکلوڈ راستے (`-I`) اور لائبریری راستے (`-L`)۔

## C فنکشنز کا اعلان

C فنکشن ایسے اعلان ہوتا ہے جیسے V فنکشن، مگر نام میں `C.` اور بغیر باڈی کے:

```v ignore
fn C.my_c_function(int) int
fn C.sqrt(f64) f64
```

یہ ایک ہے جو چلتا ہے:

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

## سرحد کے پار ٹائپس

| C | V |
|---|---|
| `int` | `int` |
| `float` | `f32` |
| `double` | `f64` |
| `void*` | `voidptr` |
| `T*` | `&T` |

C اسٹرنگ لٹرلز `c'text'` لکھے جاتے ہیں۔

## V فنکشنز C کو برآمد کرنا

```v ignore
@[export: 'my_v_function']
fn my_v_function(x int) int {
	return x * 2
}
```

C طرف `my_v_function` نام کا فنکشن نظر آتا ہے۔

## میموری کے قواعد

- C کو دیا گیا V پوائنٹر اس وقت تک آزاد یا منتقل نہ ہو جب تک C اسے تھامے ہو۔
- V آبجیکٹ اسکوپ سے باہر جانے کے بعد C پوائنٹر نہ رکھے۔
- ہر `unsafe` بلاک جتنا ممکن ہو چھوٹا رکھیں، اس تبصرہ کے ساتھ کہ یہ کیوں
  درست ہے۔

## بنانا

```bash
v main.v                      # default C backend
v -cc gcc main.v              # choose the C compiler
v -cflags "-O2" main.v        # extra C compiler flags
v -shared -o libmylib.so mylib.v   # build a shared library
```

## حوالہ

| شکل | مطلب |
|---|---|
| `#include "x.h"` | C ہیڈر شامل کریں |
| `#flag -lm` | C کمپائلر کو فلیگ دیں |
| `fn C.f(int) int` | C فنکشن اعلان کریں |
| `c'text'` | C اسٹرنگ لٹرل |
| `@[export: 'name']` | V فنکشن C نام سے برآمد کریں |
| `voidptr` | بغیر ٹائپ C پوائنٹر |
| `unsafe { ... }` | پوائنٹر کام جو کمپائلر جانچ نہیں سکتا |

## اگلا

[ضمیمہ F: ترجمے](appendix-f-translations.md)
