# باب ۱۶: C انٹراپ

V C میں کمپائل ہوتا ہے، اور یہی C انٹراپ کو غیر معمولی طور پر براہ راست بنا دیتا ہے: آپ C
ہیڈر شامل کرتے ہیں، جو فنکشنز چاہیے ہوں انہیں V طرف دوبارہ اعلان کرتے ہیں، اور انہیں بلاتے ہیں۔ یہی
دروازہ دونوں طرف کھلتا ہے - `@[export]` نشان زد V فنکشن C سے لنک کیا جا سکتا ہے۔
یہ باب C بلانے، C سے بلائے جانے، اور ان ٹائپ اور میموری
قواعد کا احاطہ کرتا ہے جو طے کرتے ہیں کہ سرحد محفوظ ہے یا نہیں۔

جہاں ہو سکے `C.` کالیں `foo.c.v` نامی فائلوں میں رکھیں: یہ لاحقہ کمپائلر (اور قارئین) کو بتاتا ہے
کہ فائل بیک اینڈ سے مخصوص ہے، اور `-Wimpure-v` کو عام کوڈ میں گھس آئے انٹراپ کو نشان زد کرنے دیتا ہے۔

## بنیادی باتیں

### C فنکشن بلانا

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

تین لکیریں کام کرتی ہیں:

- `#include <math.h>` بنا ہوا C میں پیسٹ ہوتا ہے، تاکہ C کمپائلر
  اصل اعلان دیکھے۔
- `fn C.sqrt(f64) f64` صرف اسی فنکشن کا دوبارہ اعلان کرتا ہے جسے آپ بلاتے ہیں، V ٹائپس کے ساتھ۔ V
  ہیڈر پارس نہیں کرتا، اس لیے جب تک آپ یہ لائن نہ لکھیں اسے `sqrt` کے بارے میں کچھ معلوم نہیں۔ اسے
  کوئی باڈی درکار نہیں - عمل درآمد C لائبریری میں رہتا ہے۔
- `#flag linux -lm` صرف لینکس پر C لنکر کو `-lm` دیتا ہے، جہاں `sqrt`
  میتھ لائبریری میں رہتا ہے۔ ونڈوز پر لائن نظر انداز ہو جاتی ہے اور پروگرام
  پھر بھی بنتا ہے۔

`C.` اعلان میں پیرامیٹر کے نام اختیاری ہیں؛ صرف ٹائپس اہم ہیں۔

### C اسٹرنگ لٹرلز

جو C فنکشنز متن لیتے ہیں وہ عام طور پر `char*` لیتے ہیں۔ V میں C اسٹرنگ
لٹرل `c'...'` سے لکھیں - یہ صفر پر ختم ہونے والی C اسٹرنگ ہے، V اسٹرنگ نہیں:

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

`byteptr` خام بائٹس کی طرف پوائنٹر ہے - وہ ٹائپ جو `puts` اپنی C
اسٹرنگ دلیل کے لیے قبول کرتا ہے۔ `c'...'` عام V اسٹرنگز کے برعکس انٹرپولیشن **نہیں** کرتا:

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

یہ لفظی متن `hello ${name}` پرنٹ کرتا ہے۔ پہلے V طرف اسٹرنگ بنائیں،
پھر اس کی C نمائندگی دیں۔

### V اسٹرنگز C کو دینا

V اسٹرنگ صفر پر ختم ہوتی ہے، اور اس کی `str` فیلڈ بنیادی `char*` ہے۔
پیرامیٹر کو `charptr` (یا `&char`) اعلان کریں اور `s.str` دیں:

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

`uint` واپسی قدر کے لیے C کے `size_t` سے مطابقت رکھتا ہے۔ V اسٹرنگ اس وقت تک زندہ رہنی چاہیے جب تک C
پوائنٹر استعمال کرے - جس کی یہاں ضمانت ہے، کیونکہ کال `s` کے اسکوپ سے باہر جانے سے پہلے واپس آ جاتی ہے۔

دوسری طرف واپس آتے ہوئے، `cstring_to_vstring` کسی C اسٹرنگ کو V
اسٹرنگ میں کاپی کرتا ہے۔ یہ غیر محفوظ ہے کیونکہ V جانچ نہیں سکتا کہ پوائنٹر درست ہے یا
ختم شدہ:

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

### ویریڈک C فنکشنز

`printf` اور اس کا خاندان فارمیٹ کے ساتھ متغیر تعداد میں دلیلیں لیتا ہے۔ V
انہیں `...voidptr` کے طور پر اعلان کرتا ہے، اور فارمیٹ پیرامیٹر کو `const_format &char`
تاکہ `const` ضائع نہ ہو:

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

V اسٹرنگ کے لیے `name.str` دیں اور اعداد کے لیے خود قدر۔ C کمپائلر
دلیلوں کے خلاف فارمیٹ کی جانچ نہیں کر سکتا - غلط `%` اسپیسفائر غیر متعین سلوک ہے، V کی خرابی نہیں۔

### کال بیکس

جو C فنکشن فنکشن پوائنٹر لے، وہ مطابق سگنیچر والا V فنکشن قبول کرتا ہے۔
`atexit` سب سے چھوٹی مثال ہے:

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

زیادہ دلچسپ کیس `qsort` ہے، جہاں C آپ کے موازنہ کرنے والے فنکشن کو
کئی بار بلاتا ہے:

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

کال بیک کو بغیر ٹائپ کے پوائنٹرز ملتے ہیں، اس لیے یہ انہیں `unsafe` کے اندر واپس `&int` میں
کاسٹ کرتا ہے۔ `nums.data` ارے کا بفر ہے، `nums.len` اس کی لمبائی، اور
`sizeof(int)` عنصر کا سائز - تینوں وہی ہیں جو `qsort` توقع کرتا ہے۔

### C سے V بلانا

جن فنکشنز کو C کو دیکھنا چاہیے انہیں `@[export: 'name']` سے نشان زد کریں:

```v no_run
@[export: 'v_add']
fn add(a int, b int) int {
	return a + b
}
```

اسے مشترکہ لائبریری کے طور پر بنائیں:

```bash
v -shared -o libvmath.so mylib.v
```

C طرف، برآمد شدہ علامت `v_add` ہے:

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

لائبریری میں صرف `@[export]` فنکشنز نظر آتے ہیں - سادہ V فنکشن نہیں۔
اگر C طرف کسی بڑے بلڈ کا حصہ ہو، تو آپ V سے C سورس بھی منگوا کر خود
کمپائل کر سکتے ہیں:

```bash
v -o out.c mylib.v
```

## گہرا جائزہ

### C structs

C struct کو `struct C.Name` کے طور پر دوبارہ اعلان کیا جاتا ہے۔ آپ کو صرف وہی فیلڈز درکار ہیں جو استعمال ہوں،
لیکن ان کی ٹائپس اور ترتیب C تعریف سے مطابقت رکھنی چاہیے۔ C `int` 32 بٹس ہے، اس لیے
فیلڈ کی ٹائپ `i32` ہے - V کا اپنا `int` 64-بٹ ہدف پر 64 بٹس ہے:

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

ایپاک ایک مقررہ ٹائم اسٹیمپ ہے، اس لیے آؤٹ پٹ آج کی تاریخ پر منحصر نہیں۔
`C.gmtime` پوائنٹر واپس کرتا ہے، اور V فیلڈز خودکار طور پر ڈی ریفرنس کرتا ہے۔

جب C ٹائپ کسی گمنام struct کا typedef ہو، `@[typedef]` شامل کریں۔ `FILE` جیسا مبہم
ہینڈل صرف نام چاہتا ہے - کوئی فیلڈز نہیں - کیونکہ V کبھی صرف پوائنٹر ہی چھوتا ہے:

```v ignore
#include <stdio.h>

@[typedef]
struct C.FILE {}

fn C.fopen(const_filename &char, const_mode &char) &C.FILE
fn C.fclose(stream &C.FILE) int
```

### ہدایات اور فلیگز

| ہدایت | اثر |
|---|---|
| `#include "file.h"` | ہیڈر کو بنا ہوا C میں پیسٹ کریں |
| `#include <file.h>` | وہی، سسٹم ہیڈرز کے لیے |
| `#flag -lm` | C کمپائلر/لنکر کو فلیگ دیں |
| `#flag -I/path` | انکلوڈ ڈائریکٹری شامل کریں |
| `#flag -L/path` | لائبریری ڈائریکٹری شامل کریں |
| `#flag linux -lm` | فلیگ صرف لینکس ہدف کے لیے لگائیں |

ہر فلیگ اپنی الگ لائن پر۔ `#include` صرف C طرف اثر کرتا ہے: V کو آپ کی بلائی ہر چیز کے لیے `fn C.`
اعلانات پھر بھی درکار ہوتے ہیں۔

### سرحد کے پار ٹائپس

| C | V |
|---|---|
| `int` (struct فیلڈ) | `i32` |
| `int` (فنکشن سگنیچر) | `int` |
| `unsigned` / `size_t` | `uint` |
| `float` / `double` | `f32` / `f64` |
| `char*` | `charptr` یا `&char` |
| `const char*` | `const_name &char` |
| `void*` | `voidptr` |
| `T*` | `&T` |
| فنکشن پوائنٹر | `fn (...) ...` |

`C.int` کوئی ایسی ٹائپ نہیں جسے V اظہارات میں استعمال کر سکیں - `C.int(42)` نامعلوم C
فنکشن کے بارے میں خرابی ہے۔ V کی اپنی ٹائپس استعمال کریں؛ اوپر کا نقشہ وہ ہے جو C
طرف دیکھے گا۔

### `unsafe` اور میموری

پوائنٹر کاسٹس اور C پوائنٹر کے ذریعے پڑھنے کے لیے `unsafe` درکار ہے:

```v ignore
raw := voidptr(0)
ip := unsafe { &int(raw) }   // treat a voidptr as &int
val := unsafe { *ip }        // read through it
```

جو قواعد اسے درست رکھتے ہیں:

- C کو دیا گیا پوائنٹر جتنی دیر C اسے استعمال کرے، کارآمد رہنا چاہیے۔ مالک V قدر کو
  اسکوپ سے باہر نہ جانے دیں، اور GC کو اسے منتقل نہ کرنے دیں۔
- V میں رکھا گیا C پوائنٹر اس C آبجیکٹ سے زیادہ نہ جینا چاہیے جس کی طرف وہ اشارہ کرتا ہے۔
- ہر `unsafe` بلاک چھوٹا رکھیں اور تبصرہ کریں کہ کاسٹ کیوں درست ہے۔

### C کو V میں ترجمہ کرنا

`v translate` C سورس کو V میں بدلتا ہے:

```bash
v translate myheader.h
```

یہ بیرونی C2V ٹول پر انحصار کرتا ہے، جسے V پہلی بار استعمال پر `~/.vmodules/c2v` میں ڈاؤن لوڈ کرتا ہے۔
نتیجہ ایک نقطۂ آغاز ہے: ترجمہ شدہ کوڈ کو اکثر صفائی درکار ہوتی ہے، اور V سے مخصوص ٹائپس (`char*` کے بجائے `string`) ہاتھ سے اپنانے پڑتی ہیں۔

## عام غلطیاں

| غلطی | کیا ہوتا ہے | حل |
|---|---|---|
| `C.int(42)` | کمپائل خرابی: unknown C function | `i32(42)` یا `int(42)` استعمال کریں |
| `c'hello ${name}'` | متن لفظی لیا جاتا ہے | V اسٹرنگ بنائیں، `.str` دیں |
| کوئی `fn C.` اعلان نہیں | کمپائل خرابی: unknown function | C فنکشن کو V ٹائپس کے ساتھ اعلان کریں |
| `#include` غائب | C کمپائلر کی خرابی، V کی نہیں | ہیڈر شامل کریں |
| لینکس پر `-lm` غائب | `sqrt`، `sin`، ... کے لیے لنکر خرابی | `#flag linux -lm` |
| دوبارہ اعلان شدہ C struct میں `int` فیلڈ | 64-بٹ پر غلط سائز اور لے آؤٹ | `i32` استعمال کریں |
| مالک مرنے کے بعد C پوائنٹر پڑھنا | غیر متعین سلوک | مالک کو زندہ رکھیں |
| `unsafe` سے باہر `cstring_to_vstring(p)` | غیر محفوظ کال پر کمپائلر وارننگ | اسے `unsafe { }` میں لپیٹیں |

## حوالہ

| شکل | مطلب |
|---|---|
| `#include <x.h>` | C ہیڈر شامل کریں |
| `#flag -lm` | کمپائلر/لنکر فلیگ دیں |
| `fn C.name(args) ret` | C فنکشن اعلان کریں |
| `c'text'` | C اسٹرنگ لٹرل (بغیر انٹرپولیشن) |
| `s.str` | V اسٹرنگ کے پیچھے `char*` |
| `unsafe { cstring_to_vstring(p) }` | C اسٹرنگ کو V اسٹرنگ میں کاپی کریں |
| `struct C.Name { ... }` | C struct دوبارہ اعلان کریں |
| `@[typedef] struct C.Name {}` | typedef شدہ C struct دوبارہ اعلان کریں |
| `@[export: 'name']` | V فنکشن C کو برآمد کریں |
| `voidptr` / `byteptr` / `charptr` | بغیر ٹائپ / بائٹ / متن پوائنٹرز |
| `v -shared -o lib.so file.v` | مشترکہ لائبریری بنائیں |
| `v -o out.c file.v` | کمپائل کرنے کے بجائے C خارج کریں |
| `v translate file.c` | C کو V میں ترجمہ کریں (C2V درکار) |

## مشقیں

1. `<stdlib.h>` سے C کا `abs` ایک `int` کے لیے اعلان کر کے بلائیں، پھر `<math.h>` سے C کا `fabs` ایک `f64` کے لیے۔
2. V فنکشن `fn clamp(x int, lo int, hi int) int` لکھیں، اسے `v_clamp` کے طور پر برآمد کریں، اور مشترکہ لائبریری بنا کر رکھیں۔ علامت `objdump -p lib.dll | findstr v_clamp` سے جانچیں (یا Unix پر `nm`)۔
3. `qsort` اور V کال بیک سے اسٹرنگز کا ارے C میں ترتیب دیں۔ اشارہ: عناصر `&char` پوائنٹرز ہیں، اور کال بیک دو `&&char` قدروں کا موازنہ `C.strcmp` سے کرتا ہے۔

## اگلا

[باب ۱۷: جدید خصوصیات](ch17-advanced-features.md)
