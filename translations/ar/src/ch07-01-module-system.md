# نظام الوحدات

برنامج V مجموعة من الوحدات. الوحدة مجلد من ملفات `.v` يتشارك
نطاق أسماء واحداً: كل تعريف في ذلك المجلد يرى كل تعريف آخر،
بصرف النظر عن الملف الذي يعيش فيه. والاستيرادات تربط الوحدات، واسم الوحدة
هو ما تكتبه قبل النقطة.

هذا التصميم هو سبب بقاء مشروع V مقروءاً وهو ينمو. تقسّم الكود إلى
مجلدات حسب المسؤولية، ويحصل كل مجلد على نطاق أسماء واحد، ولا يستطيع ملف
الوصول إلى مجلد آخر إلا عبر `import` صريح.

## الأساسيات

### البرنامج وحدة

كل ملف `.v` ينتمي إلى وحدة. نقطة الدخول هي `fn main()` في
وحدة `main`، والملف بلا تعريف وحدة جزء من `main`:

```v
fn main() {
    println('hello from module main')
}
```
```output
hello from module main
```

كتابة التعريف صريحاً مسموحة أيضاً، ومفيدة عندما لا يكون الملف
بوضوح نقطة الدخول:

```v
module main

fn main() {
    println('explicit module main')
}
```
```output
explicit module main
```

### استيراد وحدة

`import` يجلب وحدة أخرى إلى الملف. ثم تستدعي
تعريفاتها العامة عبر اسم الوحدة:

```v
import math

fn main() {
    println(math.sqrt(16))
    println(math.max(2, 7))
}
```
```output
4.0
7
```

الاستيراد لكل ملف، لا لكل مشروع. على ملف آخر في الوحدة نفسها أن
يكتب `import` الخاص به إن أراد استخدام `math` أيضاً.

### وحدتك الخاصة

الوحدة مجرد مجلد بجانب كودك:

```
my_project/
├── v.mod
├── main.v
└── calc/
    ├── calc.v
    └── extra.v
```

`calc/calc.v` يعرّف الوحدة ويعلّم ما يجوز للخارج استخدامه بـ
`pub`:

```v ignore
module calc

pub const version = '1.0'

pub fn add(a int, b int) int {
    return a + b
}

fn secret() int {
    return 42
}
```

`calc/extra.v` ملف ثانٍ في الوحدة نفسها. يتشارك النطاق، لذا
يستدعي `add` و `secret` دون استيراد أي شيء:

```v ignore
module calc

pub fn double(x int) int {
    return add(x, x)
}

pub fn answer() int {
    return secret()
}
```

`main.v` يستورد المجلد باسم وحدته:

```v ignore
import calc

fn main() {
    println(calc.add(2, 3))
    println(calc.double(4))
    println(calc.answer())
    println(calc.version)
}
```

### تشغيل مشروع

يوجد أمران مختلفان، والفرق مهم:

```bash
v run .          # compile every .v file in the main module directory
v run main.v     # compile just this file
```

`v run .` هو أمر المشروع. إذا استدعى `main.v` مساعداً يعيش في
`util.v`، فـ `v run .` وحده يراه؛ و`v run main.v` يبلّغ `unknown function:
helper`. استخدم `v run .` أثناء تطوير برنامج متعدد الملفات.

### الاستيرادات الانتقائية والأسماء البديلة

الاستيراد الكامل ليس الشكل الوحيد. الأقواس المعقوفة تجلب أسماء محددة إلى
النطاق، و`as` يعيد تسمية الوحدة:

```v
import math as m

fn main() {
    println(m.abs(-3))
}
```
```output
3
```

```v
import math { max, min }

fn main() {
    println(max(2, 7))
    println(min(2, 7))
}
```
```output
7
2
```

الاستيراد الانتقائي ما زال استيراد وحدة - يتحقق المصرِّف من وجود
كل اسم تسرده وأنه عام.

### الوحدات الفرعية

المجلد داخل مجلد وحدة هو وحدة فرعية. اسم وحدتها هو اسم مجلدها
نفسه، ومسار الاستيراد يجمعهما بنقطة:

```
shapes/
├── shapes.v          module shapes
└── circle/
    └── circle.v      module circle
```

```v ignore
// shapes/circle/circle.v
module circle

import math

pub fn area(r f64) f64 {
    return math.pi * r * r
}

pub fn name() string {
    return 'circle'
}
```

```v ignore
// main.v
import shapes.circle

fn main() {
    println(circle.area(2))
    println(circle.name())
}
```

مسار الاستيراد `shapes.circle`، لكن الاسم الذي تستدعيه هو المقطع الأخير:
`circle.area`، لا `shapes.circle.area`.

### v.mod

`v.mod` يعلّم جذر المشروع ويصفه:

```v ignore
Module {
    name: 'my_project'
    description: 'My first V project'
    version: '0.1.0'
    license: 'MIT'
    dependencies: []
}
```

البناء العادي لا يتطلبه - `v run .` يصرّف مجلداً بدونه -
لكن VPM و `v link` وحل الاعتماديات يقرؤونه، لذا يجب أن يملكه كل مشروع
سيُشارَك أو يُثبَّت. قائمة `dependencies` هي ما يثبّته
`v install` بلا وسائط.

### تهيئة الوحدة

يمكن للوحدة تعريف `fn init()`. تعمل مرة واحدة عند استيراد الوحدة،
قبل `main`:

```v ignore
// db/db.v
module db

fn init() {
    println('db ready')
}

pub fn connect() string {
    return 'connected'
}
```

أبقِ `init` صغيرة. فهي تعمل كأثر جانبي للاستيراد، وهذا يجعلها مكاناً سيئاً
لعمل قد لا يتوقعه المستدعي.

## التعمق أكثر

- **نطاق أسماء واحد لكل وحدة.** كل الملفات في مجلد تتشاركه. ترتيب الملفات
  لا يهم، والمساعد الخاص في `calc.v` قابل للاستدعاء من
  `extra.v`.
- **اسم الوحدة يجب أن يطابق اسم المجلد.** مجلد `calc` الذي يقول ملفه
  `module maths` يفشل بـ `bad module definition: main.v imports
  module "calc" but calc/calc.v is defined as module 'maths'`.
- **مسار البحث** هو مجلد المشروع، ثم `vlib` (المكتبة القياسية)، ثم
  مجلدات الوحدات العامة (VMODULES). لهذا يجد `import math` المكتبة
  القياسية بينما يجد `import calc` مجلدك.
- **ثوابت الموقع وقت التصريف.** `@MOD` اسم الوحدة الحالية و
  `@FILE` مسار الملف الحالي:

  ```v
  fn main() {
      println(@MOD)
  }
  ```
```output
main
```

  في وحدة مكتبة يطبع `@MOD` اسم تلك الوحدة؛ وفي برنامج يطبع
  `main`.
- **التوثيق يتبع الظهور.** `v doc calc` يطبع الواجهة العامة للوحدة -
  الثوابت والدوال والأنواع والدوال المرتبطة التي هي `pub` - وهذا
  يجعله طريقة سريعة لمراجعة ما تكشفه الوحدة فعلاً.
- **لا تُعد استخدام اسم من المكتبة القياسية.** وحدة محلية باسم `math`
  تتعارض مع `vlib/math` على مستوى C (`conflicting types for 'math__abs'`).
  اختر اسماً خاصاً بالمشروع.

## أخطاء شائعة

| الخطأ | ما يحدث | الإصلاح |
|---|---|---|
| `module maths` في مجلد اسمه `calc` | `bad module definition: main.v imports module "calc" but calc/calc.v is defined as module 'maths'` | اجعل اسم الوحدة مساوياً لاسم المجلد |
| `v run main.v` ومساعد يعيش في `util.v` | `unknown function: helper` | استخدم `v run .` |
| استيراد وحدة وعدم استخدامها أبداً | تحذير: `module 'os' is imported but never used` | أزل الاستيراد، أو اكتب `import os as _` |
| تسمية وحدة باسم وحدة من المكتبة القياسية | تعارض نوع على مستوى C وقت البناء | اختر اسم وحدة فريداً |
| استدعاء `shapes.circle.area()` لـ `import shapes.circle` | `unknown function` على `shapes` | استدعِ `circle.area()` |
| نسيان `pub` على دالة تستوردها | `function ... is private` | علّم التعريف `pub` |

## مرجع

| الشكل | المعنى |
|---|---|
| `module name` | يعرّف وحدة هذا الملف (اختياري لـ `main`) |
| `import m` | استورد الوحدة `m`، واستدعها كـ `m.fn()` |
| `import m { a, b }` | استورد الوحدة `m`، واجلب `a` و `b` إلى النطاق |
| `import m as x` | استورد الوحدة `m`، واستدعها كـ `x.fn()` |
| `import parent.child` | استورد وحدة فرعية، واستدعها كـ `child.fn()` |
| `pub fn f()` | صدّر دالة إلى وحدات أخرى |
| `pub const c = 1` | صدّر ثابتاً |
| `pub struct S {}` | صدّر نوعاً |
| `fn init()` | تعمل مرة واحدة عند استيراد الوحدة |
| `@MOD` / `@FILE` | اسم الوحدة الحالية / مسار الملف |
| `v run .` | ابنِ وشغّل الوحدة الرئيسية في المجلد الحالي |
| `v run file.v` | ابنِ وشغّل ملفاً واحداً |
| `v doc m` | اطبع الواجهة العامة للوحدة `m` |

## تمارين

1. أنشئ وحدة `greet` فيها `pub fn hello(name string) string`، واستوردها
   من `main.v`، وشغّل المشروع بـ `v run .`.
2. قسّم برنامجاً واحداً إلى ملفين في الوحدة نفسها: مساعد خاص في
   `util.v` يستخدمه `main.v`. تأكد أن `v run main.v` يفشل و`v run .`
   ينجح.
3. أضف وحدة فرعية `shapes/circle` واستوردها كـ `shapes.circle`. اشرح
   لماذا الاستدعاء `circle.area(2)` وليس `shapes.circle.area(2)`.

## التالي

[الظهور](ch07-02-visibility.md)
