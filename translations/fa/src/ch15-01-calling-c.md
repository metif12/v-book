# فراخوانی C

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

## رشته‌های ثابت C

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

## پاس دادن رشته‌های V به C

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

## توابع C variadic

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
