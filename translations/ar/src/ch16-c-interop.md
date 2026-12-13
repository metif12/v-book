# الفصل 16: التفاعل مع C

تُصرَّف V إلى C، وهذا يجعل التفاعل مع C مباشراً بشكل غير عادي: تضمّن ترويسة C،
وتعيد تعريف الدوال التي تحتاجها على جانب V، وتستدعيها. الباب نفسه
يعمل في الاتجاهين - فدالة V معلَّمة `@[export]` يمكن ربطها من C.
يغطي هذا الفصل استدعاء C، والاستدعاء من C، وقواعد الأنواع والذاكرة
التي تحدد ما إذا كانت الحدود آمنة.

أبقِ استدعاءات `C.` في ملفات باسم `foo.c.v` عندما تستطيع: فاللاحقة تخبر
المصرِّف (والقراء) أن الملف خاص بالخلفية، وتتيح
`-Wimpure-v` الإشارة إلى تفاعل تسرب إلى الكود العادي.

## الأساسيات

### استدعاء دالة C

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

ثلاثة أسطر تقوم بالعمل:

- `#include <math.h>` يُلصق في C المولَّد، فيرى مصرِّف C
  التعريف الحقيقي.
- `fn C.sqrt(f64) f64` يعيد تعريف الدالة التي تستدعيها فقط، بأنواع V. فـ V
  لا تحلل الترويسة، ولا تعرف شيئاً عن `sqrt` حتى تكتب
  هذا السطر. لا يحتاج إلى جسم - فالتنفيذ يعيش في مكتبة C.
- `#flag linux -lm` يمرر `-lm` إلى رابط C على Linux فقط، حيث يعيش `sqrt`
  في مكتبة الرياضيات. على Windows يُتجاهل السطر ويظل البرنامج
  يُبنى.

أسماء المعاملات اختيارية في تعريف `C.`؛ الأنواع وحدها تهم.

### حرفيات نصوص C

دوال C التي تأخذ نصاً تأخذ عادةً `char*`. في V، اكتب حرفي نص C
بـ `c'...'` - إنه نص C منتهٍ بصفر، لا نص V:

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

`byteptr` مؤشر إلى بايتات خام - النوع الذي يقبله `puts` لوسيط نص C.
و`c'...'` **لا** تستوفي، خلافاً لنصوص V العادية:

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

يطبع النص الحرفي `hello ${name}`. ابنِ النص على جانب V
أولاً، ثم مرّر تمثيله في C.

### تمرير نصوص V إلى C

نص V منتهٍ بصفر، وحقله `str` هو `char*` الأساس. عرّف المعامل
`charptr` (أو `&char`) ومرّر `s.str`:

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

`uint` يطابق `size_t` في C لقيمة الإرجاع. يجب أن يبقى نص V حياً
بينما يستخدم C المؤشر - وهذا مضمون هنا، لأن الاستدعاء يعود
قبل أن يخرج `s` من النطاق.

في الاتجاه الآخر، `cstring_to_vstring` ينسخ نص C إلى نص
V. إنه غير آمن لأن V لا تستطيع التحقق من صلاحية المؤشر أو انتهائه بصفر:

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

### دوال C المتغيرة العدد

`printf` وعائلتها تأخذ صيغة زائد عدداً متغيراً من الوسائط. V
تعرّفها كـ `...voidptr`، ومعامل الصيغة كـ `const_format &char`
حتى لا تضيع `const`:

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

مرّر `name.str` لنص V والقيمة نفسها للأعداد. مصرِّف C
لا يستطيع التحقق من الصيغة مقابل الوسائط - محدد `%` خاطئ سلوك غير معرّف،
لا خطأ V.

### الاستدعاءات الراجعة (Callbacks)

دالة C التي تأخذ مؤشر دالة تقبل دالة V بتوقيع مطابق.
`atexit` أصغر مثال:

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

الحالة الأكثر إثارةً هي `qsort`، حيث تستدعي C دالة المقارنة عدة
مرات:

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

الاستدعاء الراجع يستقبل مؤشرات بلا نوع، فيحوّلها إلى `&int` داخل
`unsafe`. `nums.data` مخزن المصفوفة، و`nums.len` طولها، و
`sizeof(int)` حجم العنصر - الثلاثة هي ما يتوقعه `qsort`.

### استدعاء V من C

علّم الدوال التي يجب أن تراها C بـ `@[export: 'name']`:

```v no_run
@[export: 'v_add']
fn add(a int, b int) int {
	return a + b
}
```

ابنِها كمكتبة مشتركة:

```bash
v -shared -o libvmath.so mylib.v
```

على جانب C، الرمز المصدَّر هو `v_add`:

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

الدوال المعلَّمة `@[export]` فقط مرئية في المكتبة - أما دالة V العادية فليست كذلك.
إذا كان جانب C جزءاً من بناء أكبر، يمكنك أيضاً طلب مصدر C من V
وتصريفه بنفسك:

```bash
v -o out.c mylib.v
```

## التعمق أكثر

### Structs C

يُعاد تعريف struct C كـ `struct C.Name`. تحتاج فقط الحقول التي تستخدمها،
لكن أنواعها وترتيبها يجب أن تطابق تعريف C. `int` في C هو 32 بت، لذا
نوع الحقل `i32` - أما `int` الخاصة بـ V فهي 64 بت على هدف 64-بت:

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

الحقبة طابع زمني ثابت، فالمخرجات لا تعتمد على تاريخ اليوم.
`C.gmtime` تعيد مؤشراً، وV تفكّ إشارة الحقول تلقائياً.

عندما يكون نوع C اسم مستعار لـ struct مجهول، أضف `@[typedef]`. والمقبض المعتم
مثل `FILE` يحتاج الاسم فقط - بلا حقول - لأن المؤشر هو كل ما
تلمسه V أبداً:

```v ignore
#include <stdio.h>

@[typedef]
struct C.FILE {}

fn C.fopen(const_filename &char, const_mode &char) &C.FILE
fn C.fclose(stream &C.FILE) int
```

### التوجيهات والعلمات

| التوجيه | التأثير |
|---|---|
| `#include "file.h"` | ألصق ترويسة في C المولَّد |
| `#include <file.h>` | الشيء نفسه، لترويسات النظام |
| `#flag -lm` | مرّر علماً إلى مصرِّف/رابط C |
| `#flag -I/path` | أضف مجلد تضمين |
| `#flag -L/path` | أضف مجلد مكتبات |
| `#flag linux -lm` | طبّق العلم فقط عند استهداف Linux |

كل علم في سطره. `#include` يؤثر فقط في جانب C: فـ V ما زالت
تحتاج تعريفات `fn C.` لكل ما تستدعيه.

### الأنواع عبر الحدود

| C | V |
|---|---|
| `int` (حقل struct) | `i32` |
| `int` (توقيع دالة) | `int` |
| `unsigned` / `size_t` | `uint` |
| `float` / `double` | `f32` / `f64` |
| `char*` | `charptr` أو `&char` |
| `const char*` | `const_name &char` |
| `void*` | `voidptr` |
| `T*` | `&T` |
| مؤشر دالة | `fn (...) ...` |

`C.int` ليس نوعاً تستطيع استخدامه في تعبيرات V - `C.int(42)` خطأ
عن دالة C غير معروفة. استخدم أنواع V نفسها؛ والجدول أعلاه ما سيراه
جانب C.

### `unsafe` والذاكرة

تحويلات المؤشرات والقراءة عبر مؤشر C تحتاج `unsafe`:

```v ignore
raw := voidptr(0)
ip := unsafe { &int(raw) }   // treat a voidptr as &int
val := unsafe { *ip }        // read through it
```

القواعد التي تبقي هذا سليماً:

- المؤشر الممرَّر إلى C يجب أن يبقى صالحاً ما دام C يستخدمه. لا تدع
  قيمة V المالكة تخرج من النطاق، ولا تدع GC تحركه.
- مؤشر C المخزّن في V يجب ألا يعيش أطول من كائن C الذي يشير إليه.
- أبقِ كل بلوك `unsafe` صغيراً وعلّق لماذا التحويل صالح.

### ترجمة C إلى V

`v translate` يحوّل مصدر C إلى V:

```bash
v translate myheader.h
```

يعتمد على أداة C2V الخارجية، التي تنزّلها V إلى `~/.vmodules/c2v`
عند أول استخدام. النتيجة نقطة بداية: الكود المترجم يحتاج غالباً إلى
تنظيف، وأنواع V الخاصة (`string` بدلاً من `char*`) يجب تبنّيها
يدوياً.

## أخطاء شائعة

| الخطأ | ما يحدث | الإصلاح |
|---|---|---|
| `C.int(42)` | خطأ تصريف: unknown C function | استخدم `i32(42)` أو `int(42)` |
| `c'hello ${name}'` | النص يؤخذ حرفياً | ابنِ نص V، ومرّر `.str` |
| لا تعريف `fn C.` | خطأ تصريف: unknown function | عرّف دالة C بأنواع V |
| نسيان `#include` | خطأ مصرِّف C، لا خطأ V | أضف الترويسة |
| نسيان `-lm` على Linux | خطأ رابط لـ `sqrt`، `sin`، ... | `#flag linux -lm` |
| حقل `int` في struct C معاد تعريفه | حجم وتخطيط خاطئان على 64-بت | استخدم `i32` |
| قراءة مؤشر C بعد موت مالكه | سلوك غير معرّف | أبقِ المالك حياً |
| `cstring_to_vstring(p)` خارج `unsafe` | تحذير المصرِّف عن استدعاء غير آمن | غلّفه في `unsafe { }` |

## مرجع

| الشكل | المعنى |
|---|---|
| `#include <x.h>` | ضمّن ترويسة C |
| `#flag -lm` | مرّر علماً للمصرِّف/الرابط |
| `fn C.name(args) ret` | عرّف دالة C |
| `c'text'` | حرفي نص C (بلا استيفاء) |
| `s.str` | `char*` خلف نص V |
| `unsafe { cstring_to_vstring(p) }` | انسخ نص C إلى نص V |
| `struct C.Name { ... }` | أعد تعريف struct C |
| `@[typedef] struct C.Name {}` | أعد تعريف struct C باسم مستعار |
| `@[export: 'name']` | صدّر دالة V إلى C |
| `voidptr` / `byteptr` / `charptr` | مؤشرات بلا نوع / بايت / نص |
| `v -shared -o lib.so file.v` | ابنِ مكتبة مشتركة |
| `v -o out.c file.v` | أخرج C بدلاً من التصريف |
| `v translate file.c` | ترجم C إلى V (يحتاج C2V) |

## تمارين

1. عرّف واستدعِ `abs` من C من `<stdlib.h>` لـ `int`، ثم `fabs` من C من `<math.h>` لـ `f64`.
2. اكتب دالة V `fn clamp(x int, lo int, hi int) int`، صدّرها كـ `v_clamp`، وابنِها كمكتبة مشتركة. افحص الرمز بـ `objdump -p lib.dll | findstr v_clamp` (أو `nm` على Unix).
3. رتّب مصفوفة نصوص في C بـ `qsort` واستدعاء راجع من V. تلميح: العناصر مؤشرات `&char`، والاستدعاء الراجع يقارن قيمتي `&&char` بـ `C.strcmp`.

## التالي

[الفصل 17: الميزات المتقدمة](ch17-advanced-features.md)
