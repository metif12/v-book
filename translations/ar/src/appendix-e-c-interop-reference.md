# الملحق E: مرجع التفاعل بين V و C

تُصرَّف V عبر C، فالتحدث إلى C مباشر: ضمّن الترويسة، وعرّف
الدالة، وتولّد V الاستدعاء. هذا الملحق هو المرجع السريع؛
والجولة الموجّهة في [الفصل 16: التفاعل مع C](ch16-c-interop.md).

اصطلاح يستحق الاتباع من اليوم الأول: أبقِ استدعاءات `C.` في ملفات باسم
`foo.c.v` (واستدعاءات `JS.` في `foo.js.v`). حينها يعرف المصرِّف أي كود
خاص بالخلفية، ويستطيع `-Wimpure-v` الإشارة إلى استدعاء تفاعل تسرّب
إلى الكود العادي.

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

[الملحق F: الترجمات](appendix-f-translations.md)
