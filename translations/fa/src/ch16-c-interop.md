# فصل ۱۶: همکاری با C

V به C کامپایل می‌شود، و این همکاری با C را غیرعادی مستقیم می‌کند: یک هدر C را include می‌کنید، توابع لازم را در سمت V دوباره اعلان می‌کنید و آن‌ها را صدا می‌زنید. همان در به هر دو سمت باز می‌شود - تابع V که `@[export]` علامت خورده از C قابل لینک است. این فصل فراخوانی C، فراخوانی از C، و قواعد نوع و حافظه‌ای که تعیین می‌کنند مرز امن است یا نه را پوشش می‌دهد.

تا جایی که می‌توانید فراخوانی‌های `C.` را در فایل‌هایی به نام `foo.c.v` نگه دارید: این پسوند به کامپایلر (و خواننده‌ها) می‌گوید فایل مخصوص یک backend است، و اجازه می‌دهد `-Wimpure-v` همکاری‌ای که به کد معمولی فرار کرده را علامت بزند.

## مبانی

### فراخوانی یک تابع C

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

سه خط کار را انجام می‌دهند:

- `#include <math.h>` در C تولیدشده چسبانده می‌شود، بنابراین کامپایلر C اعلان واقعی را می‌بیند.
- `fn C.sqrt(f64) f64` فقط تابعی که صدا می‌زنید را با انواع V دوباره اعلان می‌کند. V هدر را تجزیه نمی‌کند، پس تا این خط را ننوشته باشید چیزی درباره `sqrt` نمی‌داند. به بدنه نیاز ندارد - پیاده‌سازی در کتابخانه C زندگی می‌کند.
- `#flag linux -lm` فلگ `-lm` را فقط در لینوکس به لینکر C می‌دهد، جایی که `sqrt` در کتابخانه ریاضی است. روی ویندوز خط نادیده گرفته می‌شود و برنامه هنوز ساخته می‌شود.

نام پارامترها در اعلان `C.` اختیاری است؛ فقط انواع مهم‌اند.

### رشته‌های ثابت C

توابع C که متن می‌گیرند معمولاً `char*` می‌گیرند. در V یک رشته ثابت C با `c'...'` بنویسید - این یک رشته C صفر‌پایان است، نه رشته V:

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

`byteptr` اشاره‌گری به بایت‌های خام است - نوعی که `puts` برای آرگومان رشته C خود می‌پذیرد. `c'...'` برخلاف رشته‌های معمولی V درون‌یابی **نمی‌کند**:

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

متن عینی `hello ${name}` را چاپ می‌کند. اول رشته را در سمت V بسازید، سپس نمای C آن را پاس دهید.

### پاس دادن رشته‌های V به C

یک رشته V صفر‌پایان است و فیلد `str` آن همان `char*` زیرین است. پارامتر را `charptr` (یا `&char`) اعلان کنید و `s.str` را پاس دهید:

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

`uint` با `size_t` در C برای مقدار بازگشتی مطابقت دارد. رشته V باید تا وقتی C از اشاره‌گر استفاده می‌کند زنده بماند - که اینجا تضمین شده، چون فراخوانی پیش از خروج `s` از محدوده برمی‌گردد.

در مسیر برگشت، `cstring_to_vstring` یک رشته C را به رشته V کپی می‌کند. ناامن است چون V نمی‌تواند بررسی کند اشاره‌گر معتبر یا پایان‌یافته است:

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

### توابع C variadic

`printf` و خانواده‌اش یک قالب به علاوه تعداد متغیری آرگومان می‌گیرند. V آن‌ها را `...voidptr` اعلان می‌کند و پارامتر قالب را `const_format &char` تا `const` از دست نرود:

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

برای رشته V مقدار `name.str` و برای اعداد خود مقدار را پاس دهید. کامپایلر C نمی‌تواند قالب را با آرگومان‌ها بررسی کند - یک مشخص‌کننده `%` اشتباه رفتار تعریف‌نشده است، نه خطای V.

### کال‌بک‌ها

تابع C که اشاره‌گر تابع می‌گیرد، تابع V با امضای منطبق را می‌پذیرد. `atexit` کوچک‌ترین مثال است:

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

مورد جالب‌تر `qsort` است، جایی که C تابع مقایسه شما را بارها صدا می‌زند:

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

کال‌بک اشاره‌گرهای بی‌نوع می‌گیرد، پس آن‌ها را داخل `unsafe` به `&int` برمی‌گرداند. `nums.data` بافر آرایه است، `nums.len` طولش و `sizeof(int)` اندازه عنصر - هر سه همان چیزی است که `qsort` انتظار دارد.

### فراخوانی V از C

توابعی که C باید ببیند را با `@[export: 'name']` علامت بزنید:

```v no_run
@[export: 'v_add']
fn add(a int, b int) int {
	return a + b
}
```

آن را به عنوان کتابخانه مشترک بسازید:

```bash
v -shared -o libvmath.so mylib.v
```

در سمت C، نماد صادرشده `v_add` است:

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

فقط توابع `@[export]` در کتابخانه قابل مشاهده‌اند - تابع ساده V نه. اگر سمت C بخشی از ساخت بزرگ‌تری است، می‌توانید از V سورس C هم بخواهید و خودتان کامپایل کنید:

```bash
v -o out.c mylib.v
```

## عمیق‌تر

### struct های C

یک struct C به صورت `struct C.Name` دوباره اعلان می‌شود. فقط فیلدهایی که استفاده می‌کنید لازم است، اما انواع و ترتیبشان باید با تعریف C مطابق باشد. `int` در C ۳۲ بیتی است، پس نوع فیلد `i32` است - `int` خود V روی هدف ۶۴ بیتی ۶۴ بیتی است:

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

مبدأ یک برچسب زمانی ثابت است، پس خروجی به تاریخ امروز وابسته نیست. `C.gmtime` اشاره‌گر برمی‌گرداند و V فیلدها را خودکار ارجاع‌زدایی می‌کند.

وقتی نوع C یک typedef از struct بی‌نام است، `@[typedef]` اضافه کنید. یک دسته مات مثل `FILE` فقط به نام نیاز دارد - بدون فیلد - چون اشاره‌گر تنها چیزی است که V هرگز لمس می‌کند:

```v ignore
#include <stdio.h>

@[typedef]
struct C.FILE {}

fn C.fopen(const_filename &char, const_mode &char) &C.FILE
fn C.fclose(stream &C.FILE) int
```

### دستورها و فلگ‌ها

| دستور | اثر |
|---|---|
| `#include "file.h"` | چسباندن یک هدر در C تولیدشده |
| `#include <file.h>` | همان، برای هدرهای سیستمی |
| `#flag -lm` | پاس دادن یک فلگ به کامپایلر/لینکر C |
| `#flag -I/path` | افزودن پوشه include |
| `#flag -L/path` | افزودن پوشه کتابخانه |
| `#flag linux -lm` | اعمال فلگ فقط هنگام هدف‌گیری لینوکس |

هر فلگ در خط خودش. `#include` فقط بر سمت C اثر دارد: V هنوز برای هر چیزی که صدا می‌زنید به اعلان‌های `fn C.` نیاز دارد.

### انواع در دو سوی مرز

| C | V |
|---|---|
| `int` (فیلد struct) | `i32` |
| `int` (امضای تابع) | `int` |
| `unsigned` / `size_t` | `uint` |
| `float` / `double` | `f32` / `f64` |
| `char*` | `charptr` یا `&char` |
| `const char*` | `const_name &char` |
| `void*` | `voidptr` |
| `T*` | `&T` |
| اشاره‌گر تابع | `fn (...) ...` |

`C.int` نوعی نیست که در عبارات V استفاده کنید - `C.int(42)` خطایی درباره تابع C ناشناخته است. از انواع خود V استفاده کنید؛ نگاشت بالا همان چیزی است که سمت C می‌بیند.

### `unsafe` و حافظه

تبدیل اشاره‌گر و خواندن از طریق اشاره‌گر C به `unsafe` نیاز دارد:

```v ignore
raw := voidptr(0)
ip := unsafe { &int(raw) }   // treat a voidptr as &int
val := unsafe { *ip }        // read through it
```

قواعدی که این را سالم نگه می‌دارند:

- اشاره‌گری که به C پاس داده می‌شود باید تا وقتی C از آن استفاده می‌کند معتبر بماند. نگذارید مقدار V مالک از محدوده خارج شود و نگذارید GC آن را جابه‌جا کند.
- اشاره‌گر C ذخیره‌شده در V نباید بیشتر از شیء C که به آن اشاره می‌کند عمر کند.
- هر بلوک `unsafe` را کوچک نگه دارید و توضیح دهید چرا تبدیل معتبر است.

### ترجمه C به V

`v translate` سورس C را به V تبدیل می‌کند:

```bash
v translate myheader.h
```

به ابزار خارجی C2V تکیه دارد که V در اولین استفاده آن را در `~/.vmodules/c2v` دانلود می‌کند. نتیجه یک نقطه شروع است: کد ترجمه‌شده اغلب به پاک‌سازی نیاز دارد و انواع مخصوص V (`string` به جای `char*`) باید دستی پذیرفته شوند.

## اشتباهات رایج

| اشتباه | چه اتفاقی می‌افتد | اصلاح |
|---|---|---|
| `C.int(42)` | خطای کامپایل: تابع C ناشناخته | از `i32(42)` یا `int(42)` استفاده کنید |
| `c'hello ${name}'` | متن عینی گرفته می‌شود | یک رشته V بسازید، `.str` را پاس دهید |
| نبود اعلان `fn C.` | خطای کامپایل: تابع ناشناخته | تابع C را با انواع V اعلان کنید |
| نبود `#include` | خطای کامپایلر C، نه خطای V | هدر را اضافه کنید |
| نبود `-lm` روی لینوکس | خطای لینکر برای `sqrt`، `sin`، ... | `#flag linux -lm` |
| فیلد `int` در struct C دوباره‌اعلان‌شده | اندازه و چیدمان غلط در ۶۴ بیتی | از `i32` استفاده کنید |
| خواندن اشاره‌گر C بعد از مرگ مالکش | رفتار تعریف‌نشده | مالک را زنده نگه دارید |
| `cstring_to_vstring(p)` بیرون `unsafe` | هشدار کامپایلر درباره فراخوانی ناامن | آن را در `unsafe { }` بپیچید |

## مرجع

| شکل | معنی |
|---|---|
| `#include <x.h>` | شامل کردن یک هدر C |
| `#flag -lm` | پاس دادن فلگ کامپایلر/لینکر |
| `fn C.name(args) ret` | اعلان یک تابع C |
| `c'text'` | رشته ثابت C (بدون درون‌یابی) |
| `s.str` | `char*` پشت یک رشته V |
| `unsafe { cstring_to_vstring(p) }` | کپی رشته C به رشته V |
| `struct C.Name { ... }` | اعلان دوباره یک struct C |
| `@[typedef] struct C.Name {}` | اعلان دوباره یک struct C typedefشده |
| `@[export: 'name']` | صدور تابع V به C |
| `voidptr` / `byteptr` / `charptr` | اشاره‌گر بی‌نوع / بایتی / متنی |
| `v -shared -o lib.so file.v` | ساخت کتابخانه مشترک |
| `v -o out.c file.v` | تولید C به جای کامپایل |
| `v translate file.c` | ترجمه C به V (نیازمند C2V) |

## تمرین‌ها

1. `abs` در C را از `<stdlib.h>` برای یک `int` اعلان و فراخوانی کنید، سپس `fabs` را از `<math.h>` برای یک `f64`.
2. تابع V به نام `fn clamp(x int, lo int, hi int) int` بنویسید، آن را `v_clamp` صادر کنید و به عنوان کتابخانه مشترک بسازید. نماد را با `objdump -p lib.dll | findstr v_clamp` (یا `nm` روی یونیکس) بررسی کنید.
3. آرایه‌ای از رشته‌ها را در C با `qsort` و یک کال‌بک V مرتب کنید. راهنما: عناصر اشاره‌گرهای `&char` هستند و کال‌بک دو مقدار `&&char` را با `C.strcmp` مقایسه می‌کند.

## بعدی

[فصل ۱۷: ویژگی‌های پیشرفته](ch17-advanced-features.md)
