# الفصل 15: التفاعل مع C

تُصرَّف V إلى C، وهذا يجعل التفاعل مع C مباشراً بشكل غير عادي: تضمّن ترويسة C،
وتعيد تعريف الدوال التي تحتاجها على جانب V، وتستدعيها. الباب نفسه
يعمل في الاتجاهين - فدالة V معلَّمة `@[export]` يمكن ربطها من C.
يغطي هذا الفصل استدعاء C، والاستدعاء من C، وقواعد الأنواع والذاكرة
التي تحدد ما إذا كانت الحدود آمنة.

أبقِ استدعاءات `C.` في ملفات باسم `foo.c.v` عندما تستطيع: فاللاحقة تخبر
المصرِّف (والقراء) أن الملف خاص بالخلفية، وتتيح
`-Wimpure-v` الإشارة إلى تفاعل تسرب إلى الكود العادي.


## في هذا الفصل

- [استدعاء C](ch15-01-calling-c.md)
- [الاستدعاءات الراجعة](ch15-02-callbacks.md)
- [استدعاء V من C](ch15-03-calling-v-from-c.md)
- [التجميع المضمّن](ch15-04-inline-assembly.md)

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

## تضمين الترويسات وتمرير الأعلام

```v ignore
#include "myheader.h"
#flag -lm
#flag -I/path/to/include
#flag -L/path/to/lib
```

`#include` يلصق ترويسة C في C المولَّد. `#flag` يمرر علماً واحداً إلى
مصرِّف C لهذه الوحدة - المكتبات (`-l`)، ومسارات التضمين (`-I`) و
مسارات المكتبات (`-L`).

## تعريف دوال C

دالة C تُعرَّف كدالة V باسم فيه `C.` وبلا جسم:

```v ignore
fn C.my_c_function(int) int
fn C.sqrt(f64) f64
```

وهذه واحدة تعمل:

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

## الأنواع عبر الحدود

| C | V |
|---|---|
| `int` | `int` |
| `float` | `f32` |
| `double` | `f64` |
| `void*` | `voidptr` |
| `T*` | `&T` |

حرفيات نصوص C تُكتب `c'text'`.

## تصدير دوال V إلى C

```v ignore
@[export: 'my_v_function']
fn my_v_function(x int) int {
	return x * 2
}
```

جانب C يرى دالة باسم `my_v_function`.

## قواعد الذاكرة

- مؤشر V يُسلَّم إلى C يجب ألا يُحرَّر أو يُنقل ما دام C يحتفظ به.
- لا يجوز لـ C أن يحتفظ بالمؤشر بعد خروج كائن V من النطاق.
- أبقِ كل بلوك `unsafe` صغيراً قدر الإمكان، مع تعليق يشرح لماذا هو
  سليم.

## البناء

```bash
v main.v                      # default C backend
v -cc gcc main.v              # choose the C compiler
v -cflags "-O2" main.v        # extra C compiler flags
v -shared -o libmylib.so mylib.v   # build a shared library
```

## مرجع

| الشكل | المعنى |
|---|---|
| `#include "x.h"` | ضمّن ترويسة C |
| `#flag -lm` | مرّر علماً إلى مصرِّف C |
| `fn C.f(int) int` | عرّف دالة C |
| `c'text'` | حرفي نص C |
| `@[export: 'name']` | صدّر دالة V باسم C |
| `voidptr` | مؤشر C بلا نوع |
| `unsafe { ... }` | عمل مؤشرات لا يستطيع المصرِّف فحصه |

## التالي

[الفصل 16: الاختبار](ch16-testing.md)
